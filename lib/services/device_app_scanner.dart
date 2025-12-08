import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import '../models/membership_card.dart';
import '../services/membership_service.dart';
import '../utils/default_apps.dart';
import 'app_launcher_service.dart';

/// Service to scan device for configured membership apps
class DeviceAppScanner {
  /// Scan device for installed configured membership apps
  /// Returns list of detected app names that are configured in AppLauncherService
  /// 
  /// Note: On Android 11+ (API 30+), this uses the isAppInstalled method
  /// which respects the <queries> declarations in AndroidManifest.xml
  static Future<List<String>> scanConfiguredApps() async {
    if (!Platform.isAndroid) {
      // iOS cannot scan apps, return empty list
      print('DeviceAppScanner: iOS platform detected, skipping scan');
      return [];
    }

    try {
      print('DeviceAppScanner: Starting scan for configured apps...');

      final List<String> detectedApps = [];
      final configuredApps = AppLauncherService.getConfiguredApps();
      
      print('DeviceAppScanner: Checking ${configuredApps.length} configured apps');

      // Check each configured membership app individually
      // This method respects Android 11+ Package Visibility restrictions
      for (var appName in configuredApps) {
        final appInfo = AppLauncherService.getAppInfo(appName);
        if (appInfo == null) {
          print('DeviceAppScanner: No app info found for $appName');
          continue;
        }

        final packageName = appInfo.androidPackageName;
        print('DeviceAppScanner: Checking $appName (package: $packageName)');

        // Use Platform Channel to check if app is installed
        // This respects <queries> declarations in AndroidManifest.xml
        try {
          const platform = MethodChannel('com.example.hk_member_allinone/app_launcher');
          final isInstalled = await platform.invokeMethod<bool>('isAppInstalled', {
            'packageName': packageName,
          });

          if (isInstalled == true) {
            print('DeviceAppScanner: ✓ Found $appName');
            detectedApps.add(appName);
          } else {
            print('DeviceAppScanner: ✗ $appName not found');
          }
        } catch (e) {
          print('DeviceAppScanner: Error checking $appName: $e');
          // Continue checking other apps even if one fails
        }
      }

      print('DeviceAppScanner: Scan complete. Found ${detectedApps.length} apps: $detectedApps');
      return detectedApps;
    } catch (e, stackTrace) {
      print('DeviceAppScanner: Error scanning configured apps: $e');
      print('DeviceAppScanner: Stack trace: $stackTrace');
      return [];
    }
  }

  /// Auto-create membership card placeholders for detected configured apps
  /// Returns list of created cards
  static Future<List<MembershipCard>> createCardsForDetectedApps({
    bool onlyIfNotExists = true,
  }) async {
    final detectedApps = await scanConfiguredApps();
    final List<MembershipCard> createdCards = [];

    for (var appName in detectedApps) {
      // Check if card already exists
      if (onlyIfNotExists) {
        final existingCards = MembershipService.getAllMemberships();
        final exists = existingCards.any(
          (card) => card.appName.toLowerCase() == appName.toLowerCase(),
        );

        if (exists) {
          continue; // Skip if already exists
        }
      }

      // Create placeholder card (without QR code)
      try {
        await MembershipService.addMembership(
          appName: appName,
          qrCodeData: '', // Empty - user needs to add QR code
          classification: DefaultApps.getClassificationForApp(appName),
          qrCodeImagePath: null,
        );

        // Get the created card
        final cards = MembershipService.getAllMemberships();
        final createdCard = cards.firstWhere(
          (card) => card.appName.toLowerCase() == appName.toLowerCase(),
        );

        createdCards.add(createdCard);
      } catch (e) {
        print('Error creating card for $appName: $e');
      }
    }

    return createdCards;
  }
}

