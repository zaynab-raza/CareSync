import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/healthcare_facility.dart';

/// Exception thrown when the Overpass API request fails.
class HealthcarePlacesException implements Exception {
  const HealthcarePlacesException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service for retrieving nearby healthcare facilities from the
/// OpenStreetMap Overpass API.
///
/// Uses the public Overpass instance at `overpass-api.de`.
/// No API key required. Requests are rate-limited by the public
/// instance (~2 concurrent queries per IP) — this service makes
/// a single request per call and does not retry aggressively.
///
/// Query strategy:
/// - Searches within a 5 km radius of the given coordinates
/// - Uses `nwr` (nodes + ways + relations) to catch facilities
///   mapped as buildings/polygons, not just point nodes
/// - Uses `out center;` to get a single centroid coordinate per
///   facility (required for ways/relations)
/// - Matches hospitals, clinics, and pharmacies via both
///   `amenity=*` and `healthcare=*` tags
class HealthcarePlacesService {
  HealthcarePlacesService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _overpassEndpoint = 'https://overpass-api.de/api/interpreter';
  static const int _radiusMeters = 5000;
  static const Duration _timeout = Duration(seconds: 35);

  /// Fetches healthcare facilities near the given coordinates.
  ///
  /// Searches within a 5 km radius for hospitals, clinics, and
  /// pharmacies.
  ///
  /// Returns a list of [HealthcareFacility] objects (may be empty
  /// if no facilities are found in the area).
  ///
  /// Throws [HealthcarePlacesException] on HTTP errors, invalid
  /// responses, network failures, or timeouts.
  Future<List<HealthcareFacility>> fetchNearbyFacilities({
    required double latitude,
    required double longitude,
  }) async {
    final query = _buildQuery(latitude, longitude);

    http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_overpassEndpoint),
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              // Identify the app per OSMF Tile Usage Policy courtesy.
              // The public Overpass instance may block generic user agents.
              'User-Agent': 'CareSync/0.1.0 (Healthcare Finder)',
            },
            body: {'data': query},
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const HealthcarePlacesException(
        'Request timed out. The Overpass API may be busy — please try again.',
      );
    } on http.ClientException catch (e) {
      throw HealthcarePlacesException(
        'Network error: could not reach the Overpass API. (${e.message})',
      );
    } catch (e) {
      throw HealthcarePlacesException('Failed to fetch nearby facilities: $e');
    }

    if (response.statusCode != 200) {
      throw HealthcarePlacesException(
        'Overpass API returned HTTP ${response.statusCode}. Please try again later.',
      );
    }

    return _parseResponse(response.body);
  }

  /// Builds the Overpass QL query for healthcare facilities.
  ///
  /// Uses a union of amenity/healthcare tag matches across
  /// nodes, ways, and relations within the search radius.
  String _buildQuery(double latitude, double longitude) {
    final lat = latitude.toStringAsFixed(6);
    final lon = longitude.toStringAsFixed(6);
    final around = 'around:$_radiusMeters,$lat,$lon';

    return '''
[out:json][timeout:25];
(
  nwr["amenity"="hospital"]($around);
  nwr["healthcare"="hospital"]($around);
  nwr["amenity"="clinic"]($around);
  nwr["healthcare"="clinic"]($around);
  nwr["amenity"="doctors"]($around);
  nwr["healthcare"="doctor"]($around);
  nwr["amenity"="pharmacy"]($around);
  nwr["healthcare"="pharmacy"]($around);
);
out center;
''';
  }

  /// Parses the Overpass JSON response into facilities.
  ///
  /// Overpass may return duplicate elements when a facility matches
  /// multiple tag conditions (e.g., both `amenity=clinic` and
  /// `healthcare=clinic`). Duplicates are removed by OSM element ID.
  /// Elements without coordinates or a recognized category are skipped.
  List<HealthcareFacility> _parseResponse(String body) {
    dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (e) {
      throw HealthcarePlacesException('Invalid response from Overpass API: $e');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const HealthcarePlacesException(
        'Unexpected response format from Overpass API.',
      );
    }

    final elements = decoded['elements'];
    if (elements == null) {
      // Overpass returns no `elements` key on remark-only responses.
      // Treat as empty result rather than an error.
      return const [];
    }

    if (elements is! List) {
      throw const HealthcarePlacesException(
        'Unexpected response format from Overpass API.',
      );
    }

    final seenIds = <String>{};
    final facilities = <HealthcareFacility>[];

    for (final element in elements) {
      if (element is! Map<String, dynamic>) continue;

      final facility = HealthcareFacility.fromOverpassElement(element);
      if (facility == null) continue;

      // Deduplicate by OSM element ID (same facility may match
      // multiple tag conditions in the query union).
      if (seenIds.contains(facility.id)) continue;
      seenIds.add(facility.id);

      facilities.add(facility);
    }

    return facilities;
  }

  /// Releases underlying resources. Call when the service is no longer needed.
  void dispose() {
    _client.close();
  }
}
