/// Category of a healthcare facility, derived from OpenStreetMap tags.
enum FacilityCategory {
  hospital,
  clinic,
  pharmacy;

  /// Human-readable label for UI display.
  String get label {
    switch (this) {
      case FacilityCategory.hospital:
        return 'Hospital';
      case FacilityCategory.clinic:
        return 'Clinic';
      case FacilityCategory.pharmacy:
        return 'Pharmacy';
    }
  }
}

/// Represents a healthcare facility returned by the Overpass API.
///
/// Fields that are not present in OpenStreetMap data remain null —
/// no values are invented or defaulted.
class HealthcareFacility {
  const HealthcareFacility({
    required this.id,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.name,
    this.address,
    this.phone,
    this.openingHours,
  });

  /// Unique identifier based on the OSM element type and ID.
  /// Format: `"node/12345"`, `"way/67890"`, or `"relation/111"`.
  final String id;

  /// Facility name from the `name` tag, or null if not mapped.
  final String? name;

  /// Facility category classified from OSM tags.
  final FacilityCategory category;

  /// Latitude coordinate.
  final double latitude;

  /// Longitude coordinate.
  final double longitude;

  /// Formatted address assembled from `addr:*` tags, or null if unavailable.
  final String? address;

  /// Phone number from `phone` or `contact:phone` tag, or null if unavailable.
  final String? phone;

  /// Opening hours from the `opening_hours` tag, or null if unavailable.
  final String? openingHours;

  /// Parses an Overpass API element into a [HealthcareFacility].
  ///
  /// Handles both node elements (with top-level `lat`/`lon`) and
  /// way/relation elements (with `center.lat`/`center.lon` from
  /// `out center;`).
  ///
  /// Returns null if:
  /// - The element has no usable coordinates
  /// - The element tags do not match any healthcare category
  static HealthcareFacility? fromOverpassElement(Map<String, dynamic> element) {
    final tags = element['tags'] as Map<String, dynamic>? ?? const {};

    final category = _classifyFromTags(tags);
    if (category == null) return null;

    // Coordinates: nodes have lat/lon at top level; ways/relations
    // have center.lat/center.lon when queried with `out center;`.
    double? lat;
    double? lon;

    if (element['lat'] != null && element['lon'] != null) {
      lat = (element['lat'] as num).toDouble();
      lon = (element['lon'] as num).toDouble();
    } else if (element['center'] != null) {
      final center = element['center'] as Map<String, dynamic>;
      if (center['lat'] != null && center['lon'] != null) {
        lat = (center['lat'] as num).toDouble();
        lon = (center['lon'] as num).toDouble();
      }
    }

    if (lat == null || lon == null) return null;

    final type = element['type']?.toString() ?? 'node';
    final osmId = element['id'];
    final id = '$type/$osmId';

    // Name — use `name` tag only; do not fall back to invented values.
    final name = _nonEmptyString(tags['name']);

    // Address — assemble from addr:* tags when present.
    final address = _buildAddress(tags);

    // Phone — check `phone` first, then `contact:phone`.
    final phone = _nonEmptyString(tags['phone']) ?? _nonEmptyString(tags['contact:phone']);

    // Opening hours.
    final openingHours = _nonEmptyString(tags['opening_hours']);

    return HealthcareFacility(
      id: id,
      category: category,
      latitude: lat,
      longitude: lon,
      name: name,
      address: address,
      phone: phone,
      openingHours: openingHours,
    );
  }

  /// Classifies a facility from OSM tags.
  ///
  /// Priority order: hospital > pharmacy > clinic.
  /// This ensures elements tagged with multiple healthcare keys
  /// (e.g., `amenity=pharmacy` + `healthcare=clinic`) are categorized
  /// by their most specific facility type.
  static FacilityCategory? _classifyFromTags(Map<String, dynamic> tags) {
    final amenity = tags['amenity']?.toString().toLowerCase();
    final healthcare = tags['healthcare']?.toString().toLowerCase();

    // Hospitals
    if (amenity == 'hospital' || healthcare == 'hospital') {
      return FacilityCategory.hospital;
    }

    // Pharmacies
    if (amenity == 'pharmacy' || healthcare == 'pharmacy') {
      return FacilityCategory.pharmacy;
    }

    // Clinics
    if (amenity == 'clinic' ||
        healthcare == 'clinic' ||
        amenity == 'doctors' ||
        healthcare == 'doctor') {
      return FacilityCategory.clinic;
    }

    return null;
  }

  /// Assembles a formatted address from `addr:*` tags.
  ///
  /// Returns null if no address components are present.
  static String? _buildAddress(Map<String, dynamic> tags) {
    final parts = <String>[];

    final street = _nonEmptyString(tags['addr:street']);
    final houseNumber = _nonEmptyString(tags['addr:housenumber']);
    final city = _nonEmptyString(tags['addr:city']);
    final postcode = _nonEmptyString(tags['addr:postcode']);

    if (street != null && houseNumber != null) {
      parts.add('$street $houseNumber');
    } else if (street != null) {
      parts.add(street);
    } else if (houseNumber != null) {
      parts.add(houseNumber);
    }

    if (city != null) parts.add(city);
    if (postcode != null) parts.add(postcode);

    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  static String? _nonEmptyString(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }
}
