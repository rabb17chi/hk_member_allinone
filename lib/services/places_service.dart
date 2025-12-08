import '../utils/hk_shopping_malls.dart';

/// Service for finding nearby shopping malls using local data
/// No API calls needed - works offline!
class PlacesService {
  /// Search for nearby shopping malls using local database
  /// Returns list of malls sorted by distance
  static Future<List<ShoppingMall>> searchNearbyShoppingMalls({
    required double latitude,
    required double longitude,
    double radiusMeters = 2000, // 2km radius
  }) async {
    // Use local database - no API calls!
    return HKShoppingMalls.findNearbyMalls(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );
  }

  /// Get the membership app name for a mall (if exists)
  static String? getMembershipAppNameForMall(String mallName) {
    // Find the mall in our local database
    final mall = HKShoppingMalls.allMalls.firstWhere(
      (m) => m.name.toLowerCase() == mallName.toLowerCase(),
      orElse: () => ShoppingMall(
        name: '',
        latitude: 0,
        longitude: 0,
        address: '',
      ),
    );
    
    return mall.membershipAppName;
  }
}

