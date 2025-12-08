import 'package:geolocator/geolocator.dart';
import 'permission_service.dart';

class LocationService {
  /// Get current location
  /// Returns null if permission is denied or location cannot be determined
  static Future<Position?> getCurrentLocation() async {
    try {
      // Check if location permission is granted
      final hasPermission = await PermissionService.isLocationGranted();
      
      if (!hasPermission) {
        // Request permission
        final granted = await PermissionService.requestLocationPermission();
        if (!granted) {
          return null;
        }
      }

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  /// Check if location services (GPS) are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Calculate distance between two coordinates in meters
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}

