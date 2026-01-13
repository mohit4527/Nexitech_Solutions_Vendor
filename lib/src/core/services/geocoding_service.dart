/// Geocoding service for automatic coordinate fetching
///
/// Converts address strings to latitude/longitude coordinates
/// using the geocoding package
library;

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class GeocodingService {
  /// Get coordinates from address
  static Future<Map<String, double>?> getCoordinatesFromAddress({
    required String street,
    required String city,
    required String state,
    required String pincode,
  }) async {
    try {
      // Create full address string
      final fullAddress = '$street, $city, $state, $pincode, India';

      print('🌍 [GEOCODING] Getting coordinates for: $fullAddress');

      // Get locations from address
      List<Location> locations = await locationFromAddress(fullAddress);

      if (locations.isNotEmpty) {
        final location = locations.first;
        print(
            '✅ [GEOCODING] Coordinates found: ${location.latitude}, ${location.longitude}');

        return {
          'latitude': location.latitude,
          'longitude': location.longitude,
        };
      } else {
        print('❌ [GEOCODING] No coordinates found for address');
        return null;
      }
    } catch (e) {
      print('❌ [GEOCODING] Error getting coordinates: $e');

      // Try fallback with city and state only
      try {
        final fallbackAddress = '$city, $state, India';
        print('🔄 [GEOCODING] Trying fallback address: $fallbackAddress');

        List<Location> fallbackLocations =
            await locationFromAddress(fallbackAddress);

        if (fallbackLocations.isNotEmpty) {
          final location = fallbackLocations.first;
          print(
              '✅ [GEOCODING] Fallback coordinates found: ${location.latitude}, ${location.longitude}');

          return {
            'latitude': location.latitude,
            'longitude': location.longitude,
          };
        }
      } catch (fallbackError) {
        print('❌ [GEOCODING] Fallback also failed: $fallbackError');
      }

      return null;
    }
  }

  /// Get current location coordinates
  static Future<Map<String, double>?> getCurrentLocation() async {
    try {
      // Check location permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ [GEOCODING] Location services are disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('❌ [GEOCODING] Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('❌ [GEOCODING] Location permissions are permanently denied');
        return null;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      print(
          '✅ [GEOCODING] Current location: ${position.latitude}, ${position.longitude}');

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    } catch (e) {
      print('❌ [GEOCODING] Error getting current location: $e');
      return null;
    }
  }

  /// Validate coordinates
  static bool isValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;

    // Basic coordinate validation for India
    return latitude >= 8.0 &&
        latitude <= 37.0 && // India latitude range
        longitude >= 68.0 &&
        longitude <= 97.0; // India longitude range
  }
}
