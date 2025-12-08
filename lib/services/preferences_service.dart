import 'package:hive_flutter/hive_flutter.dart';

/// Service to manage user preferences
class PreferencesService {
  static const String _boxName = 'user_preferences';
  static Box? _box;

  // Preference keys
  static const String _keyTapBehavior = 'tap_behavior';
  
  // Default values
  static const String _defaultTapBehavior = 'qr_code'; // 'qr_code' or 'open_app'

  /// Initialize preferences service
  static Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox(_boxName);
    }
  }

  /// Get tap behavior preference
  /// Returns 'qr_code' or 'open_app'
  static String getTapBehavior() {
    if (_box == null) return _defaultTapBehavior;
    return _box!.get(_keyTapBehavior, defaultValue: _defaultTapBehavior) as String;
  }

  /// Set tap behavior preference
  /// [behavior] should be 'qr_code' or 'open_app'
  static Future<void> setTapBehavior(String behavior) async {
    if (_box == null) {
      await init();
    }
    await _box!.put(_keyTapBehavior, behavior);
  }

  /// Check if tap behavior is set to open app
  static bool shouldOpenApp() {
    return getTapBehavior() == 'open_app';
  }

  /// Check if tap behavior is set to show QR code
  static bool shouldShowQRCode() {
    return getTapBehavior() == 'qr_code';
  }

  /// Reset all preferences to default values
  static Future<void> resetAllPreferences() async {
    if (_box == null) {
      await init();
    }
    await _box!.clear();
  }
}

