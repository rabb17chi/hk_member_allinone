/// App classification categories for Hong Kong membership apps
class AppClassifications {
  static const String mallShopping = 'Mall & Shopping';
  static const String dining = 'Dining & Food';
  static const String fashion = 'Fashion & Dressing';
  static const String supermarket = 'Supermarket';
  static const String convenience = 'Convenience Store';
  static const String pharmacy = 'Pharmacy & Health';
  static const String entertainment = 'Entertainment';
  static const String transport = 'Transport';
  static const String other = 'Other';

  /// List of all available classifications
  static List<String> get allClassifications => [
        mallShopping,
        dining,
        fashion,
        supermarket,
        convenience,
        pharmacy,
        entertainment,
        transport,
        other,
      ];

  /// Get icon for classification
  static String getIcon(String classification) {
    switch (classification) {
      case mallShopping:
        return 'shopping_bag';
      case dining:
        return 'restaurant';
      case fashion:
        return 'checkroom';
      case supermarket:
        return 'store';
      case convenience:
        return 'local_convenience_store';
      case pharmacy:
        return 'local_pharmacy';
      case entertainment:
        return 'movie';
      case transport:
        return 'directions_transit';
      default:
        return 'category';
    }
  }
}

