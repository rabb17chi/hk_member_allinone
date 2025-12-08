import 'app_classifications.dart';

/// Default Hong Kong membership apps with their classifications
class DefaultApps {
  /// Map of app names to their default classifications
  static Map<String, String> get defaultAppClassifications => {
    // Mall & Shopping
    'The Point': AppClassifications.mallShopping,
    'MoneyBack': AppClassifications.mallShopping,
    'yuu': AppClassifications.mallShopping,
    'Harbour City': AppClassifications.mallShopping,
    'Times Square': AppClassifications.mallShopping,
    'APM': AppClassifications.mallShopping,
    'Festival Walk': AppClassifications.mallShopping,
    'IFC Mall': AppClassifications.mallShopping,
    'Landmark': AppClassifications.mallShopping,
    'Pacific Place': AppClassifications.mallShopping,
    'Elements': AppClassifications.mallShopping,
    'Citygate Outlets': AppClassifications.mallShopping,
    'K11': AppClassifications.mallShopping,
    'Langham Place': AppClassifications.mallShopping,
    'MegaBox': AppClassifications.mallShopping,
    'New Town Plaza': AppClassifications.mallShopping,
    'Telford Plaza': AppClassifications.mallShopping,
    'Tuen Mun Town Plaza': AppClassifications.mallShopping,
    'YOHO Mall': AppClassifications.mallShopping,
    'D2 Place': AppClassifications.mallShopping,
    'ShopBack': AppClassifications.mallShopping,

    // Supermarket
    'ParknShop': AppClassifications.supermarket,
    'Wellcome': AppClassifications.supermarket,
    'Market Place': AppClassifications.supermarket,
    'Fusion': AppClassifications.supermarket,
    'Taste': AppClassifications.supermarket,
    '3hreesixty': AppClassifications.supermarket,
    'AEON': AppClassifications.supermarket,
    'Don Don Donki': AppClassifications.supermarket,
    'City\'super': AppClassifications.supermarket,
    'Great': AppClassifications.supermarket,

    // Convenience Stores
    '7-Eleven': AppClassifications.convenience,
    'Circle K': AppClassifications.convenience,
    'OK便利店': AppClassifications.convenience,

    // Dining & Food
    'OpenRice': AppClassifications.dining,
    'Deliveroo': AppClassifications.dining,
    'Foodpanda': AppClassifications.dining,
    'KFC': AppClassifications.dining,
    'McDonald\'s': AppClassifications.dining,
    'Fairwood': AppClassifications.dining,
    'Pizza Hut': AppClassifications.dining,
    'Starbucks': AppClassifications.dining,
    'Pacific Coffee': AppClassifications.dining,
    'Chatime': AppClassifications.dining,
    'Gong Cha': AppClassifications.dining,
    'KOI Thé': AppClassifications.dining,
    'Tiger Sugar': AppClassifications.dining,
    'Genki Sushi': AppClassifications.dining,
    'Sushi Express': AppClassifications.dining,
    'Pepper Lunch': AppClassifications.dining,
    'Yoshinoya': AppClassifications.dining,
    'Ajisen Ramen': AppClassifications.dining,

    // Fashion & Dressing
    'UNIQLO': AppClassifications.fashion,
    'H&M': AppClassifications.fashion,
    'ZARA': AppClassifications.fashion,
    'GAP': AppClassifications.fashion,
    'Mango': AppClassifications.fashion,
    'COS': AppClassifications.fashion,
    'MUJI': AppClassifications.fashion,
    'I.T': AppClassifications.fashion,
    'Lane Crawford': AppClassifications.fashion,
    'DFS': AppClassifications.fashion,

    // Pharmacy & Health
    'Watsons': AppClassifications.pharmacy,
    'Mannings': AppClassifications.pharmacy,
    'Guardian': AppClassifications.pharmacy,
    'Sasa': AppClassifications.pharmacy,
    'Bonjour': AppClassifications.pharmacy,

    // Entertainment
    'UA Cinemas': AppClassifications.entertainment,
    'Broadway Cinemas': AppClassifications.entertainment,
    'MCL Cinemas': AppClassifications.entertainment,
    'AMC Cinemas': AppClassifications.entertainment,
    'Cinema City': AppClassifications.entertainment,

    // Transport
    'MTR': AppClassifications.transport,
    'Octopus': AppClassifications.transport,
    'Citybus': AppClassifications.transport,
    'KMB': AppClassifications.transport,
    'New World First Bus': AppClassifications.transport,
  };

  /// Get default classification for an app name
  /// Returns 'Other' if not found
  static String getClassificationForApp(String appName) {
    return defaultAppClassifications[appName] ?? AppClassifications.other;
  }

  /// Get list of all default app names
  static List<String> get allAppNames => defaultAppClassifications.keys.toList();

  /// Search apps by name (case-insensitive)
  static List<String> searchApps(String query) {
    if (query.isEmpty) return allAppNames;
    final lowerQuery = query.toLowerCase();
    return allAppNames
        .where((app) => app.toLowerCase().contains(lowerQuery))
        .toList();
  }
}

