import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io' show Platform;

class PermissionService {
  /// Check if photo library permission is granted
  /// On iOS, this also checks for limited access (iOS 14+)
  static Future<bool> isPhotoLibraryGranted() async {
    final status = await Permission.photos.status;
    // On iOS 14+, limited access is also considered usable
    return status == PermissionStatus.granted || status == PermissionStatus.limited;
  }

  /// Get current permission status
  static Future<PermissionStatus> getPhotoLibraryStatus() async {
    return await Permission.photos.status;
  }

  /// Request photo library permission
  /// On iOS, this will show the native permission dialog
  static Future<bool> requestPhotoLibraryPermission() async {
    final status = await Permission.photos.request();
    // On iOS 14+, limited access is acceptable for reading photos
    return status == PermissionStatus.granted || status == PermissionStatus.limited;
  }

  /// Check and request photo library permission
  /// Returns true if granted or limited (iOS 14+), false otherwise
  static Future<bool> checkAndRequestPhotoLibrary() async {
    // Check current status
    final currentStatus = await getPhotoLibraryStatus();
    
    if (currentStatus == PermissionStatus.granted || currentStatus == PermissionStatus.limited) {
      return true;
    }

    // Request permission (will show native iOS dialog if needed)
    return await requestPhotoLibraryPermission();
  }

  /// Check if permission is permanently denied (user needs to go to settings)
  static Future<bool> isPermissionPermanentlyDenied() async {
    final status = await Permission.photos.status;
    return status == PermissionStatus.permanentlyDenied;
  }

  /// Show a dialog explaining why permission is needed
  static Future<void> showPermissionDeniedDialog(BuildContext context) async {
    final isPermanentlyDenied = await isPermissionPermanentlyDenied();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Photo Library Access Required'),
        content: Text(
          isPermanentlyDenied
              ? 'We need access to your photo library to select QR code images. '
                  'Please grant permission in your device settings.\n\n'
                  'Go to Settings > ${Platform.isIOS ? "Privacy & Security" : "Apps"} > '
                  'HK Member All-in-One > Photos'
              : 'We need access to your photo library to select QR code images. '
                  'Please grant permission when prompted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (isPermanentlyDenied)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
        ],
      ),
    );
  }

  /// Show a pre-request dialog explaining why permission is needed (optional)
  /// This can be shown before requesting permission to improve user experience
  static Future<bool?> showPreRequestDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Access Photo Library'),
        content: const Text(
          'To add membership cards, we need to access your photo library '
          'to select QR code images. Your photos will not be uploaded or shared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Allow'),
          ),
        ],
      ),
    );
  }

  /// Check if location permission is granted
  static Future<bool> isLocationGranted() async {
    final status = await Permission.location.status;
    return status == PermissionStatus.granted;
  }

  /// Get current location permission status
  static Future<PermissionStatus> getLocationStatus() async {
    return await Permission.location.status;
  }

  /// Request location permission
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status == PermissionStatus.granted;
  }
}

