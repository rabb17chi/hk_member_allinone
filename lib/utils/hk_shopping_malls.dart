import 'dart:math' as math;

/// Pre-loaded Hong Kong shopping malls with coordinates
/// This allows offline location checking without API calls
class HKShoppingMalls {
  /// Shopping mall data with coordinates and membership app mapping
  /// Note: All Sun Hung Kai Properties (新鴻基地產) malls use "The Point" membership app
  static final List<ShoppingMall> allMalls = [
    // ===== Sun Hung Kai Properties (SHKP) Malls - All use "The Point" =====

    // Kowloon - SHKP
    ShoppingMall(
      name: 'APM',
      chineseName: '創紀之城五期',
      latitude: 22.3122,
      longitude: 114.2258,
      membershipAppName: 'The Point',
      address: 'Kwun Tong',
    ),
    ShoppingMall(
      name: 'Mikiki',
      chineseName: 'Mikiki',
      latitude: 22.3281,
      longitude: 114.2069,
      membershipAppName: 'The Point',
      address: 'San Po Kong',
    ),
    ShoppingMall(
      name: 'MOKO',
      chineseName: 'MOKO新世紀廣場',
      latitude: 22.3192,
      longitude: 114.1697,
      membershipAppName: 'The Point',
      address: 'Mong Kok',
    ),
    ShoppingMall(
      name: 'Grand Century Place',
      chineseName: '新世紀廣場',
      latitude: 22.3192,
      longitude: 114.1697,
      membershipAppName: 'The Point',
      address: 'Mong Kok',
    ),
    ShoppingMall(
      name: '活@KCC',
      chineseName: '活@KCC',
      latitude: 22.3281,
      longitude: 114.2069,
      membershipAppName: 'The Point',
      address: 'Kwun Tong',
    ),

    // New Territories - SHKP
    ShoppingMall(
      name: 'New Town Plaza',
      chineseName: '新城市廣場',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'YOHO MALL',
      chineseName: '形點',
      latitude: 22.4486,
      longitude: 114.0031,
      membershipAppName: 'The Point',
      address: 'Yuen Long',
    ),
    ShoppingMall(
      name: 'V city',
      chineseName: 'V city',
      latitude: 22.3950,
      longitude: 113.9764,
      membershipAppName: 'The Point',
      address: 'Tuen Mun',
    ),
    ShoppingMall(
      name: 'V Walk',
      chineseName: 'V Walk',
      latitude: 22.3250,
      longitude: 114.1600,
      membershipAppName: 'The Point',
      address: 'Nam Cheong',
    ),
    ShoppingMall(
      name: 'East Point City',
      chineseName: '東港城',
      latitude: 22.3081,
      longitude: 114.2608,
      membershipAppName: 'The Point',
      address: 'Tseung Kwan O',
    ),
    ShoppingMall(
      name: 'Metroplaza',
      chineseName: '新都會廣場',
      latitude: 22.3564,
      longitude: 114.1258,
      membershipAppName: 'The Point',
      address: 'Kwai Fong',
    ),
    ShoppingMall(
      name: 'PopWalk',
      chineseName: 'PopWalk天晉匯',
      latitude: 22.3081,
      longitude: 114.2608,
      membershipAppName: 'The Point',
      address: 'Tseung Kwan O',
    ),
    ShoppingMall(
      name: 'Landmark North',
      chineseName: '上水廣場',
      latitude: 22.5014,
      longitude: 114.1281,
      membershipAppName: 'The Point',
      address: 'Sheung Shui',
    ),
    ShoppingMall(
      name: 'Tai Po Mega Mall',
      chineseName: '大埔超級城',
      latitude: 22.4500,
      longitude: 114.1667,
      membershipAppName: 'The Point',
      address: 'Tai Po',
    ),
    ShoppingMall(
      name: 'Tsuen Wan Plaza',
      chineseName: '荃灣廣場',
      latitude: 22.3708,
      longitude: 114.1139,
      membershipAppName: 'The Point',
      address: 'Tsuen Wan',
    ),
    ShoppingMall(
      name: 'Yuen Long Plaza',
      chineseName: '元朗廣場',
      latitude: 22.4486,
      longitude: 114.0031,
      membershipAppName: 'The Point',
      address: 'Yuen Long',
    ),
    ShoppingMall(
      name: 'Sun Tat Plaza',
      chineseName: '新達廣場',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'Tseung Kwan O Plaza',
      chineseName: '將軍澳中心',
      latitude: 22.3081,
      longitude: 114.2608,
      membershipAppName: 'The Point',
      address: 'Tseung Kwan O',
    ),
    ShoppingMall(
      name: 'Sun Town Plaza',
      chineseName: '新都廣場',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'New Sun Plaza',
      chineseName: '新太陽廣場',
      latitude: 22.2938,
      longitude: 114.1694,
      membershipAppName: 'The Point',
      address: 'Tsim Sha Tsui',
    ),
    ShoppingMall(
      name: 'Tsuen Kam Centre',
      chineseName: '荃錦中心',
      latitude: 22.3708,
      longitude: 114.1139,
      membershipAppName: 'The Point',
      address: 'Tsuen Wan',
    ),
    ShoppingMall(
      name: 'Sun Chui Shopping Centre',
      chineseName: '新翠商場',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),

    // Hong Kong Island - SHKP
    ShoppingMall(
      name: 'Windsor House',
      chineseName: '皇室大廈',
      latitude: 22.2783,
      longitude: 114.1826,
      membershipAppName: 'The Point',
      address: 'Causeway Bay',
    ),
    ShoppingMall(
      name: 'World Trade Centre',
      chineseName: '世貿中心',
      latitude: 22.2783,
      longitude: 114.1826,
      membershipAppName: 'The Point',
      address: 'Causeway Bay',
    ),
    ShoppingMall(
      name: 'Harbour North',
      chineseName: '北角匯',
      latitude: 22.2931,
      longitude: 114.2000,
      membershipAppName: 'The Point',
      address: 'North Point',
    ),
    ShoppingMall(
      name: 'Fortress Hill Plaza',
      chineseName: '置富南區廣場',
      latitude: 22.2881,
      longitude: 114.1931,
      membershipAppName: 'The Point',
      address: 'Fortress Hill',
    ),
    ShoppingMall(
      name: 'HomeSquare',
      chineseName: 'HomeSquare',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'Kam Fai Square',
      chineseName: '錦薈坊',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'Jolly Place',
      chineseName: '卓爾廣場',
      latitude: 22.3803,
      longitude: 114.1867,
      membershipAppName: 'The Point',
      address: 'Sha Tin',
    ),
    ShoppingMall(
      name: 'Chelsea Heights',
      chineseName: 'Chelsea Heights',
      latitude: 22.3564,
      longitude: 114.1081,
      membershipAppName: 'The Point',
      address: 'Tsing Yi',
    ),

    // ===== Other Developer Malls =====

    // Central/Wan Chai
    ShoppingMall(
      name: 'Harbour City',
      chineseName: '海港城',
      latitude: 22.2938,
      longitude: 114.1694,
      membershipAppName: 'Harbour City',
      address: 'Tsim Sha Tsui',
    ),
    ShoppingMall(
      name: 'Times Square',
      chineseName: '時代廣場',
      latitude: 22.2783,
      longitude: 114.1826,
      membershipAppName: 'Times Square',
      address: 'Causeway Bay',
    ),
    ShoppingMall(
      name: 'IFC Mall',
      chineseName: '國際金融中心商場',
      latitude: 22.2849,
      longitude: 114.1588,
      membershipAppName: 'IFC Mall',
      address: 'Central',
    ),
    ShoppingMall(
      name: 'Landmark',
      chineseName: '置地廣場',
      latitude: 22.2804,
      longitude: 114.1583,
      membershipAppName: 'Landmark',
      address: 'Central',
    ),
    ShoppingMall(
      name: 'Pacific Place',
      chineseName: '太古廣場',
      latitude: 22.2778,
      longitude: 114.1667,
      membershipAppName: null, // No unified membership program
      address: 'Admiralty',
    ),
    ShoppingMall(
      name: 'Elements',
      chineseName: '圓方',
      latitude: 22.3047,
      longitude: 114.1614,
      membershipAppName: 'Elements',
      address: 'Tsim Sha Tsui',
    ),

    // Kowloon - Other Developers
    ShoppingMall(
      name: 'MegaBox',
      chineseName: 'MegaBox',
      latitude: 22.3203,
      longitude: 114.2081,
      membershipAppName: null,
      address: 'Kowloon Bay',
    ),
    ShoppingMall(
      name: 'Langham Place',
      chineseName: '朗豪坊',
      latitude: 22.3175,
      longitude: 114.1692,
      membershipAppName: 'Langham Place',
      address: 'Mong Kok',
    ),
    ShoppingMall(
      name: 'Festival Walk',
      chineseName: '又一城',
      latitude: 22.3375,
      longitude: 114.1750,
      membershipAppName: 'Festival Walk',
      address: 'Kowloon Tong',
    ),
    ShoppingMall(
      name: 'K11',
      chineseName: 'K11',
      latitude: 22.3014,
      longitude: 114.1775,
      membershipAppName: 'K11',
      address: 'Tsim Sha Tsui',
    ),
    ShoppingMall(
      name: 'D2 Place',
      chineseName: 'D2 Place',
      latitude: 22.3364,
      longitude: 114.1536,
      membershipAppName: 'D2 Place',
      address: 'Lai Chi Kok',
    ),

    // New Territories - Other Developers
    ShoppingMall(
      name: 'Telford Plaza',
      chineseName: '德福廣場',
      latitude: 22.3208,
      longitude: 114.2083,
      membershipAppName: 'Telford Plaza',
      address: 'Kowloon Bay',
    ),
    ShoppingMall(
      name: 'Tuen Mun Town Plaza',
      chineseName: '屯門市廣場',
      latitude: 22.3931,
      longitude: 113.9764,
      membershipAppName: 'Tuen Mun Town Plaza',
      address: 'Tuen Mun',
    ),
    ShoppingMall(
      name: 'Citygate Outlets',
      chineseName: '東薈城',
      latitude: 22.2897,
      longitude: 113.9414,
      membershipAppName: 'Citygate Outlets',
      address: 'Tung Chung',
    ),
  ];

  /// Find nearby shopping malls within radius (in meters)
  /// Returns sorted list by distance (nearest first)
  static List<ShoppingMall> findNearbyMalls({
    required double latitude,
    required double longitude,
    double radiusMeters = 2000, // Default 2km
  }) {
    final nearbyMalls = <ShoppingMall>[];

    for (var mall in allMalls) {
      final distance = _calculateDistance(
        latitude,
        longitude,
        mall.latitude,
        mall.longitude,
      );

      if (distance <= radiusMeters) {
        nearbyMalls.add(mall.copyWith(distance: distance));
      }
    }

    // Sort by distance
    nearbyMalls.sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));

    return nearbyMalls;
  }

  /// Calculate distance between two coordinates using Haversine formula
  /// Returns distance in meters
  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371000; // Earth radius in meters

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.asin(math.sqrt(a));

    return earthRadius * c;
  }

  static double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// Find malls that have membership apps
  static List<ShoppingMall> findMallsWithMembershipApps({
    required double latitude,
    required double longitude,
    double radiusMeters = 2000,
  }) {
    final nearbyMalls = findNearbyMalls(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );

    return nearbyMalls.where((mall) => mall.hasMembershipApp).toList();
  }
}

/// Shopping mall model
class ShoppingMall {
  final String name;
  final String? chineseName; // Chinese name of the mall
  final double latitude;
  final double longitude;
  final String? membershipAppName; // null if no membership app
  final String address;
  final double? distance; // Distance in meters (calculated)

  ShoppingMall({
    required this.name,
    this.chineseName,
    required this.latitude,
    required this.longitude,
    this.membershipAppName,
    required this.address,
    this.distance,
  });

  /// Get display name (prefers Chinese name if available)
  String get displayName => chineseName ?? name;

  bool get hasMembershipApp => membershipAppName != null;

  ShoppingMall copyWith({
    String? name,
    String? chineseName,
    double? latitude,
    double? longitude,
    String? membershipAppName,
    String? address,
    double? distance,
  }) {
    return ShoppingMall(
      name: name ?? this.name,
      chineseName: chineseName ?? this.chineseName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      membershipAppName: membershipAppName ?? this.membershipAppName,
      address: address ?? this.address,
      distance: distance ?? this.distance,
    );
  }
}
