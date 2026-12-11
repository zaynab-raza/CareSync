import 'package:geolocator/geolocator.dart';

/// Exception thrown when location services are disabled on the device.
class LocationServicesDisabledException implements Exception {
  const LocationServicesDisabledException();

  @override
  String toString() => 'Location services are disabled. Please enable location in device settings.';
}

/// Exception thrown when location permission is denied by the user.
class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException();

  @override
  String toString() => 'Location permission denied. Please grant location access to find nearby facilities.';
}

/// Exception thrown when location permission is permanently denied.
class LocationPermissionDeniedForeverException implements Exception {
  const LocationPermissionDeniedForeverException();

  @override
  String toString() => 'Location permission permanently denied. Please enable location access in app settings.';
}

/// Exception thrown when location cannot be determined.
class LocationUnavailableException implements Exception {
  const LocationUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => message ?? 'Could not determine current location. Please try again.';
}

/// Service for retrieving device location using Geolocator.
///
/// Supports Android and Chrome (Web). Uses only cross-platform
/// Geolocator APIs that work on both native and web.
///
/// Web limitations (Geolocator 13.x):
/// - `getLastKnownPosition`, `openAppSettings`, `openLocationSettings`,
///   and `getServiceStatusStream` are NOT supported on web and will
///   throw `UnsupportedError`. This service avoids those methods.
/// - `isLocationServiceEnabled` always returns true on web.
/// - Geolocation requires HTTPS or localhost secure context.
class LocationService {
  const LocationService();

  /// Checks whether location services are enabled on the device.
  ///
  /// Returns true if enabled, false otherwise.
  /// On web, this always returns true (browsers don't have a separate
  /// location services toggle).
  Future<bool> isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Checks the current location permission status without requesting.
  ///
  /// Returns the current [LocationPermission] status.
  Future<LocationPermission> checkPermission() async {
    return Geolocator.checkPermission();
  }

  /// Requests location permission if not already granted.
  ///
  /// Returns true if permission is granted (whileInUse or always),
  /// false if denied.
  ///
  /// Note: On Android 12+, users may grant approximate location only.
  /// Both [LocationPermission.whileInUse] and [LocationPermission.always]
  /// are treated as granted — approximate location is sufficient for
  /// finding nearby facilities.
  Future<bool> requestPermissionIfNeeded() async {
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Gets the current device position.
  ///
  /// Checks if location services are enabled, ensures permission is
  /// granted (requesting if needed), then retrieves the current position.
  ///
  /// [accuracy] — Location accuracy level. Defaults to [LocationAccuracy.high]
  /// for precise location. Use [LocationAccuracy.medium] or
  /// [LocationAccuracy.low] for approximate/faster fixes (e.g., web IP-based).
  /// [timeLimit] — Optional timeout. Defaults to 15 seconds if not provided.
  /// If exceeded, throws [LocationUnavailableException].
  ///
  /// Returns the device [Position] with latitude/longitude coordinates.
  ///
  /// Throws:
  /// - [LocationServicesDisabledException] if location services are off
  /// - [LocationPermissionDeniedException] if user denies permission
  /// - [LocationPermissionDeniedForeverException] if permission is permanently denied
  /// - [LocationUnavailableException] if position cannot be determined
  Future<Position> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
    Duration? timeLimit,
  }) async {
    // Check if location services are enabled
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServicesDisabledException();
    }

    // Check current permission
    var permission = await checkPermission();

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedForeverException();
    }

    if (permission == LocationPermission.denied) {
      // Request permission
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException();
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationPermissionDeniedForeverException();
      }
    }

    // Permission granted (whileInUse or always) — get position.
    // Note: On web, getCurrentPosition triggers the browser permission
    // prompt if permission state is 'prompt'. DeniedForever handling
    // above covers the case where the browser has blocked access.
    final effectiveTimeLimit = timeLimit ?? const Duration(seconds: 15);
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: accuracy,
          timeLimit: effectiveTimeLimit,
        ),
      );
    } catch (e) {
      // Geolocator throws TimeoutException or PlatformException on failure.
      // Re-throw as a typed exception with a clear message for the UI.
      throw LocationUnavailableException('Failed to get location: $e');
    }
  }
}
