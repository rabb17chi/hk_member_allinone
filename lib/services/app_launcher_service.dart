import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;

/// Service to launch external membership apps
class AppLauncherService {
  /// Map of membership app names to their app store URLs and deep links
  static final Map<String, AppInfo> _appInfoMap = {
    'The Point': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/the-point-by-shkp/id1181866241',
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.shkp.shkmalls',
      iosDeepLink: 'thepoint://',
      androidPackageName: 'com.shkp.shkmalls',
    ),
    'Harbour City': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/harbour-city/id1234567890', // Update with actual URL
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=hk.com.harbourcity.mainapp',
      iosDeepLink: 'harbourcity://',
      androidPackageName: 'hk.com.harbourcity.mainapp',
    ),
    'Times Square': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/times-square/id1234567890',
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.timessquare',
      iosDeepLink: 'timessquare://',
      androidPackageName: 'com.timessquare',
    ),
    'yuu': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/yuu/id1234567890',
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.yuurewards.app',
      iosDeepLink: 'yuu://',
      androidPackageName: 'com.yuurewards.app',
    ),
    'MoneyBack': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/moneyback/id1234567890',
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.asw.moneyback',
      iosDeepLink: 'moneyback://',
      androidPackageName: 'com.asw.moneyback',
    ),
    'Pacific Place': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/pacific-place/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.pacificplace.app',
      iosDeepLink: 'pacificplace://',
      androidPackageName: 'com.pacificplace.app',
    ),
    'ShopBack': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/shopback/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.shopback.app',
      iosDeepLink: 'shopback://',
      androidPackageName: 'com.shopback.app',
    ),
    'McDonald\'s': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/mcdonalds/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.mcdonalds.mobileapp',
      iosDeepLink: 'mcdonalds://',
      androidPackageName: 'com.mcdonalds.mobileapp',
    ),
    'KFC': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/kfc/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.kfchk.app.and2021',
      iosDeepLink: 'kfc://',
      androidPackageName: 'com.kfchk.app.and2021',
    ),
    'Fairwood': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/fairwood/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.fairwood.app',
      iosDeepLink: 'fairwood://',
      androidPackageName: 'com.fairwood.app',
    ),
    'Yoshinoya': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/%E5%90%89%E9%87%8E%E5%AE%B6-yoshinoya/id1395388781',
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.yoshinoyahk.android',
      iosDeepLink: 'yoshinoya://',
      androidPackageName: 'com.yoshinoyahk.android',
    ),
    'Pizza Hut': AppInfo(
      iosAppStoreUrl:
          'https://apps.apple.com/hk/app/pizza-hut/id1234567890', // Update with actual URL if available
      androidPlayStoreUrl:
          'https://play.google.com/store/apps/details?id=com.pizzahut.app',
      iosDeepLink: 'pizzahut://',
      androidPackageName: 'com.pizzahut.app',
    ),
    // Add more apps as needed
  };

  /// Launch the membership app
  /// Returns true if successful, false otherwise
  static Future<bool> launchApp(String appName) async {
    final appInfo = _appInfoMap[appName];
    if (appInfo == null) {
      print('App info not found for: $appName');
      return false;
    }

    try {
      Uri launchUri;

      if (Platform.isIOS) {
        print(
            'Attempting to launch iOS app: $appName with scheme: ${appInfo.iosDeepLink}');

        // Method 1: Use Platform Channel (most reliable - direct iOS URL opening)
        try {
          const platform =
              MethodChannel('com.example.hk_member_allinone/app_launcher');
          final result = await platform.invokeMethod<bool>('launchApp', {
            'urlScheme': appInfo.iosDeepLink,
          });

          if (result == true) {
            print('Successfully launched $appName using Platform Channel');
            return true;
          } else {
            print('Platform Channel launch returned false for $appName');
          }
        } catch (e) {
          print('Platform Channel launch failed: $e');
        }

        // Method 2: Fallback to url_launcher
        launchUri = Uri.parse(appInfo.iosDeepLink);
        print('Trying url_launcher fallback: ${appInfo.iosDeepLink}');

        try {
          final launched =
              await launchUrl(launchUri, mode: LaunchMode.externalApplication);
          if (launched) {
            print('Successfully launched $appName using url_launcher');
            return true;
          }
        } catch (e) {
          print('url_launcher launch failed: $e');
        }

        // If launch failed - app not installed or cannot be launched
        print('Failed to launch $appName - app may not be installed');
        return false;
      } else if (Platform.isAndroid) {
        print(
            'Attempting to launch Android app: $appName with package: ${appInfo.androidPackageName}');

        // Method 1: Use Platform Channel (most reliable - direct Android Intent)
        try {
          const platform =
              MethodChannel('com.example.hk_member_allinone/app_launcher');
          final result = await platform.invokeMethod<bool>('launchApp', {
            'packageName': appInfo.androidPackageName,
          });

          if (result == true) {
            print('Successfully launched $appName using Platform Channel');
            return true;
          } else {
            print('Platform Channel launch returned false for $appName');
          }
        } catch (e) {
          print('Platform Channel launch failed: $e');
        }

        // Method 2: Fallback to Intent URL format
        final scheme = appInfo.iosDeepLink.replaceAll('://', '');
        final intentUrl =
            'intent://#Intent;scheme=$scheme;package=${appInfo.androidPackageName};end';
        launchUri = Uri.parse(intentUrl);
        print('Trying Intent URL fallback: $intentUrl');

        try {
          final launched =
              await launchUrl(launchUri, mode: LaunchMode.externalApplication);
          if (launched) {
            print('Successfully launched $appName using Intent URL');
            return true;
          }
        } catch (e) {
          print('Intent URL launch failed: $e');
        }

        // Method 3: Try URL scheme directly
        launchUri = Uri.parse('$scheme://');
        print('Trying URL scheme fallback: $scheme://');

        try {
          final launched =
              await launchUrl(launchUri, mode: LaunchMode.externalApplication);
          if (launched) {
            print('Successfully launched $appName using URL scheme');
            return true;
          }
        } catch (e) {
          print('URL scheme launch failed: $e');
        }

        // All methods failed - app not installed or cannot be launched
        print(
            'All launch methods failed for $appName - app may not be installed');
        return false;
      }

      return false;
    } catch (e) {
      print('Error launching app $appName: $e');
      return false;
    }
  }

  /// Check if app can be launched (installed)
  /// Note: On iOS, canLaunchUrl may not work reliably due to privacy restrictions.
  /// We'll try to launch directly instead.
  static Future<bool> canLaunchApp(String appName) async {
    final appInfo = _appInfoMap[appName];
    if (appInfo == null) {
      print('App info not found for: $appName');
      return false;
    }

    try {
      Uri launchUri;
      if (Platform.isIOS) {
        // Use Platform Channel to check if app is installed
        try {
          const platform =
              MethodChannel('com.example.hk_member_allinone/app_launcher');
          final result = await platform.invokeMethod<bool>('isAppInstalled', {
            'urlScheme': appInfo.iosDeepLink,
          });
          return result ?? false;
        } catch (e) {
          print('Error checking if app is installed: $e');
          // Fallback to url_launcher check
          launchUri = Uri.parse(appInfo.iosDeepLink);
          return await canLaunchUrl(launchUri);
        }
      } else {
        // On Android, use Platform Channel to check if app is installed
        try {
          const platform =
              MethodChannel('com.example.hk_member_allinone/app_launcher');
          final result = await platform.invokeMethod<bool>('isAppInstalled', {
            'packageName': appInfo.androidPackageName,
          });
          return result ?? false;
        } catch (e) {
          print('Error checking if app is installed: $e');
          // Fallback to URL scheme check
          final scheme = appInfo.iosDeepLink.replaceAll('://', '');
          launchUri = Uri.parse('$scheme://');
          return await canLaunchUrl(launchUri);
        }
      }
    } catch (e) {
      print('Error checking if app can be launched $appName: $e');
      return false;
    }
  }

  /// Open app store page for the app
  static Future<bool> openAppStore(String appName) async {
    final appInfo = _appInfoMap[appName];
    if (appInfo == null) {
      return false;
    }

    try {
      Uri storeUri;
      if (Platform.isIOS) {
        storeUri = Uri.parse(appInfo.iosAppStoreUrl);
      } else {
        storeUri = Uri.parse(appInfo.androidPlayStoreUrl);
      }
      return await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error opening app store for $appName: $e');
      return false;
    }
  }

  /// Get all configured app names
  static Set<String> getConfiguredApps() {
    return _appInfoMap.keys.toSet();
  }

  /// Get app info by name
  static AppInfo? getAppInfo(String appName) {
    return _appInfoMap[appName];
  }

  /// Check if app is configured
  static bool isAppConfigured(String appName) {
    return _appInfoMap.containsKey(appName);
  }
}

/// App information model
class AppInfo {
  final String iosAppStoreUrl;
  final String androidPlayStoreUrl;
  final String iosDeepLink;
  final String androidPackageName;

  AppInfo({
    required this.iosAppStoreUrl,
    required this.androidPlayStoreUrl,
    required this.iosDeepLink,
    required this.androidPackageName,
  });
}
