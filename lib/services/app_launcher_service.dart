import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

/// Service to launch external membership apps
class AppLauncherService {
  /// Map of membership app names to their app store URLs and deep links
  static final Map<String, AppInfo> _appInfoMap = {
    'The Point': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/the-point-by-shkp/id1181866241',
      androidPlayStoreUrl: 'https://play.google.com/store/apps/details?id=com.shkp.shkmalls',
      iosDeepLink: 'thepoint://',
      androidPackageName: 'com.shkp.shkmalls',
    ),
    'Harbour City': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/harbour-city/id1234567890', // Update with actual URL
      androidPlayStoreUrl: 'https://play.google.com/store/apps/details?id=com.harbourcity.app',
      iosDeepLink: 'harbourcity://',
      androidPackageName: 'com.harbourcity.app',
    ),
    'Times Square': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/times-square/id1234567890',
      androidPlayStoreUrl: 'https://play.google.com/store/apps/details?id=com.timessquare.app',
      iosDeepLink: 'timessquare://',
      androidPackageName: 'com.timessquare.app',
    ),
    'yuu': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/yuu/id1234567890',
      androidPlayStoreUrl: 'https://play.google.com/store/apps/details?id=com.yuu.app',
      iosDeepLink: 'yuu://',
      androidPackageName: 'com.yuu.app',
    ),
    'MoneyBack': AppInfo(
      iosAppStoreUrl: 'https://apps.apple.com/hk/app/moneyback/id1234567890',
      androidPlayStoreUrl: 'https://play.google.com/store/apps/details?id=com.moneyback.app',
      iosDeepLink: 'moneyback://',
      androidPackageName: 'com.moneyback.app',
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
        // Try deep link first
        launchUri = Uri.parse(appInfo.iosDeepLink);
        print('Attempting to launch iOS app: $appName with scheme: ${appInfo.iosDeepLink}');
        
        // Directly try to launch - canLaunchUrl may not work reliably on iOS
        try {
          final launched = await launchUrl(launchUri, mode: LaunchMode.externalApplication);
          if (launched) {
            print('Successfully launched $appName');
            return true;
          }
        } catch (e) {
          print('Failed to launch $appName: $e');
        }
        
        // If launch failed, fallback to App Store
        print('Falling back to App Store for $appName');
        launchUri = Uri.parse(appInfo.iosAppStoreUrl);
        return await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      } else if (Platform.isAndroid) {
        print('Attempting to launch Android app: $appName with package: ${appInfo.androidPackageName}');
        
        // Method 1: Try URL scheme (if app registered one, e.g., thepoint://)
        // Extract scheme from iOS deep link (e.g., "thepoint://" -> "thepoint")
        final scheme = appInfo.iosDeepLink.replaceAll('://', '');
        launchUri = Uri.parse('$scheme://');
        print('Trying URL scheme: $scheme://');
        
        try {
          if (await canLaunchUrl(launchUri)) {
            final launched = await launchUrl(launchUri, mode: LaunchMode.externalApplication);
            if (launched) {
              print('Successfully launched $appName using URL scheme');
              return true;
            }
          }
        } catch (e) {
          print('URL scheme launch failed: $e');
        }
        
        // Method 2: Try Intent URL format (more reliable for Android)
        // Format: intent://#Intent;scheme=SCHEME;package=PACKAGE;end
        final intentUrl = 'intent://#Intent;scheme=$scheme;package=${appInfo.androidPackageName};end';
        launchUri = Uri.parse(intentUrl);
        print('Trying Intent URL: $intentUrl');
        
        try {
          if (await canLaunchUrl(launchUri)) {
            final launched = await launchUrl(launchUri, mode: LaunchMode.externalApplication);
            if (launched) {
              print('Successfully launched $appName using Intent URL');
              return true;
            }
          }
        } catch (e) {
          print('Intent URL launch failed: $e');
        }
        
        // Method 3: Try package: scheme (direct package launch)
        final packageUrl = 'package:${appInfo.androidPackageName}';
        launchUri = Uri.parse(packageUrl);
        print('Trying package: scheme: $packageUrl');
        
        try {
          if (await canLaunchUrl(launchUri)) {
            final launched = await launchUrl(launchUri, mode: LaunchMode.externalApplication);
            if (launched) {
              print('Successfully launched $appName using package: scheme');
              return true;
            }
          }
        } catch (e) {
          print('Package scheme launch failed: $e');
        }
        
        // All methods failed - fallback to Play Store
        print('All launch methods failed, falling back to Play Store for $appName');
        launchUri = Uri.parse(appInfo.androidPlayStoreUrl);
        return await launchUrl(launchUri, mode: LaunchMode.externalApplication);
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
        launchUri = Uri.parse(appInfo.iosDeepLink);
        // On iOS, canLaunchUrl may return false even if app is installed
        // So we'll be more lenient - just check if the scheme is valid
        // The actual launch will handle the error
        return true; // Assume it can be launched, let launchApp handle errors
      } else {
        // On Android, try multiple methods
        // Method 1: URL scheme
        final scheme = appInfo.iosDeepLink.replaceAll('://', '');
        launchUri = Uri.parse('$scheme://');
        if (await canLaunchUrl(launchUri)) {
          return true;
        }
        
        // Method 2: Intent URL
        final intentUrl = 'intent://#Intent;scheme=$scheme;package=${appInfo.androidPackageName};end';
        launchUri = Uri.parse(intentUrl);
        if (await canLaunchUrl(launchUri)) {
          return true;
        }
        
        // Method 3: Package scheme
        launchUri = Uri.parse('package:${appInfo.androidPackageName}');
        return await canLaunchUrl(launchUri);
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
  static List<String> getAllConfiguredApps() {
    return _appInfoMap.keys.toList()..sort();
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

