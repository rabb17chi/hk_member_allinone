import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/membership_card.dart';
import '../../services/permission_service.dart';
import '../../services/membership_service.dart';
import '../../services/location_service.dart';
import '../../services/places_service.dart';
import '../../services/app_launcher_service.dart';
import '../../services/preferences_service.dart';
import '../../services/device_app_scanner.dart';
import '../../utils/hk_shopping_malls.dart';
import '../../utils/app_classifications.dart';
import '../../widgets/membership_card_widget.dart';
import '../edit/add_membership_page.dart';
import 'dart:io' show Platform;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;
  bool _isScanning = false;
  String _currentLocationText = 'Checking GPS...';
  ShoppingMall? _nearestMallWithApp;
  bool _isLoadingLocation = true;
  List<ShoppingMall> _nearbyMallsWithApps = [];

  void _showQRCodeDialog(BuildContext context, MembershipCard membership) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Name and Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      membership.appName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // QR Code Display
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
                child: QrImageView(
                  data: membership.qrCodeData,
                  version: QrVersions.auto,
                  size: 250.0,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              // QR Code Data (optional, for reference)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  membership.qrCodeData,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _updateLocationAndNearbyMalls();
  }

  Future<void> _updateLocationAndNearbyMalls() async {
    setState(() {
      _isLoadingLocation = true;
      _currentLocationText = 'Checking GPS...';
    });

    try {
      // First check if GPS/location services are enabled
      final isGpsEnabled = await LocationService.isLocationServiceEnabled();

      if (!isGpsEnabled) {
        if (mounted) {
          setState(() {
            _currentLocationText = 'Please turn on GPS to view malls';
            _isLoadingLocation = false;
            _nearestMallWithApp = null;
            _nearbyMallsWithApps = [];
          });
        }
        return;
      }

      // GPS is enabled, proceed with location and mall search
      setState(() {
        _currentLocationText = 'Getting location...';
      });

      // Get current location
      final position = await LocationService.getCurrentLocation();

      if (position == null) {
        if (mounted) {
          setState(() {
            _currentLocationText = 'Location unavailable';
            _isLoadingLocation = false;
            _nearestMallWithApp = null;
            _nearbyMallsWithApps = [];
          });
        }
        return;
      }

      // Search for nearby shopping malls (using local data - no API calls!)
      final nearbyMalls = await PlacesService.searchNearbyShoppingMalls(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusMeters: 2000, // 2km
      );

      // Filter malls that have membership apps
      final mallsWithApps = HKShoppingMalls.findMallsWithMembershipApps(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusMeters: 500,
      );

      if (mounted) {
        if (mallsWithApps.isNotEmpty) {
          // Get the nearest mall with membership app
          final nearestMall = mallsWithApps.first;
          // Get top 3 nearest malls with apps
          final top3Malls = mallsWithApps.take(3).toList();

          setState(() {
            _nearestMallWithApp = nearestMall;
            _nearbyMallsWithApps = top3Malls;
            _currentLocationText = nearestMall.displayName;
            _isLoadingLocation = false;
          });
        } else {
          // No malls with apps nearby, show nearest mall
          if (nearbyMalls.isNotEmpty) {
            setState(() {
              _nearbyMallsWithApps = [];
              _currentLocationText = nearbyMalls.first.displayName;
              _isLoadingLocation = false;
            });
          } else {
            setState(() {
              _nearbyMallsWithApps = [];
              _currentLocationText = 'No nearby malls';
              _isLoadingLocation = false;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentLocationText = 'Location error';
          _isLoadingLocation = false;
          _nearbyMallsWithApps = [];
        });
      }
    }
  }

  /// Get nearest 3 shopping mall apps based on GPS
  List<MembershipCard> _getNearest3MallApps(
      List<MembershipCard> allMemberships) {
    if (_nearbyMallsWithApps.isEmpty) return [];

    final List<MembershipCard> nearestApps = [];
    final Set<String> addedAppNames = {};

    for (var mall in _nearbyMallsWithApps) {
      if (mall.membershipAppName == null) continue;

      // Find matching membership card
      try {
        final matchingCard = allMemberships.firstWhere(
          (card) =>
              card.appName.toLowerCase() ==
                  mall.membershipAppName!.toLowerCase() &&
              card.classification == AppClassifications.mallShopping,
        );

        if (!addedAppNames.contains(matchingCard.appName)) {
          nearestApps.add(matchingCard);
          addedAppNames.add(matchingCard.appName);
          if (nearestApps.length >= 3) break;
        }
      } catch (e) {
        // No matching membership card found
        continue;
      }
    }

    return nearestApps;
  }

  /// Get all shopping mall apps
  List<MembershipCard> _getAllMallApps(List<MembershipCard> allMemberships) {
    return allMemberships
        .where((card) => card.classification == AppClassifications.mallShopping)
        .toList();
  }

  /// Get all food apps
  List<MembershipCard> _getAllFoodApps(List<MembershipCard> allMemberships) {
    return allMemberships
        .where((card) => card.classification == AppClassifications.dining)
        .toList();
  }

  /// Build a row widget for displaying membership cards horizontally
  /// Returns SizedBox.shrink() if no memberships to avoid showing empty state
  Widget _buildRow({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<MembershipCard> memberships,
  }) {
    // If no memberships, don't show the row at all
    if (memberships.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // Cards List (Horizontal Scroll)
        SizedBox(
          height: 200, // Fixed height for horizontal scroll
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemCount: memberships.length,
            itemBuilder: (context, index) {
              final screenWidth = MediaQuery.of(context).size.width;
              final itemWidth =
                  (screenWidth / 2) - 16; // 2 items per row with padding
              return Container(
                width: itemWidth,
                margin: const EdgeInsets.only(right: 8),
                child: MembershipCardWidget(
                  membership: memberships[index],
                  onTap: () => _handleMembershipCardTap(
                    context,
                    memberships[index],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16), // Spacing between rows
      ],
    );
  }

  void _handleMembershipCardTap(
      BuildContext context, MembershipCard membership) async {
    // Check user preference (shouldOpenApp is synchronous, no need for await)
    final shouldOpenApp = PreferencesService.shouldOpenApp();

    if (shouldOpenApp) {
      // User wants to open app - try to launch it directly
      debugPrint('Attempting to launch app: ${membership.appName}');
      final launched = await AppLauncherService.launchApp(membership.appName);

      if (!launched && mounted) {
        debugPrint(
            'Failed to launch ${membership.appName}, showing QR code as fallback');
        // If launch failed (app not installed or other error), show QR code as fallback
        _showQRCodeDialog(context, membership);
      } else {
        debugPrint('Successfully launched ${membership.appName}');
      }
      // If launched successfully, do nothing (app should open)
    } else {
      debugPrint(
          'User preference is to show QR code for ${membership.appName}');
      // Show QR code dialog (default)
      _showQRCodeDialog(context, membership);
    }
  }

  void _handleLocationTap() async {
    // Check if GPS is enabled
    final isGpsEnabled = await LocationService.isLocationServiceEnabled();

    if (!isGpsEnabled) {
      // GPS is off, show dialog to open settings
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('GPS is Turned Off'),
            content: const Text(
              'Please turn on GPS to view nearby shopping malls.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  openAppSettings(); // Open device settings
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
      }
      return;
    }

    // GPS is enabled, proceed with normal logic
    if (_nearestMallWithApp != null) {
      // Find membership card for this mall
      final appName = _nearestMallWithApp!.membershipAppName;
      if (appName != null) {
        final memberships = MembershipService.getAllMemberships();
        MembershipCard? matchingMembership;
        try {
          matchingMembership = memberships.firstWhere(
            (card) => card.appName.toLowerCase() == appName.toLowerCase(),
          );
        } catch (e) {
          matchingMembership = null;
        }

        if (matchingMembership != null && mounted) {
          _showQRCodeDialog(context, matchingMembership);
        } else {
          // Show info about the mall (user hasn't added this membership yet)
          _showMallInfoDialog();
        }
      } else {
        // Show info about the mall
        _showMallInfoDialog();
      }
    } else {
      // Refresh location
      _updateLocationAndNearbyMalls();
    }
  }

  void _showMallInfoDialog() {
    if (_nearestMallWithApp == null) return;

    final appName = _nearestMallWithApp!.membershipAppName;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_nearestMallWithApp!.displayName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Address: ${_nearestMallWithApp!.address}'),
            if (_nearestMallWithApp!.distance != null)
              Text(
                'Distance: ${(_nearestMallWithApp!.distance! / 1000).toStringAsFixed(1)} km',
              ),
            const SizedBox(height: 16),
            if (appName != null)
              Text(
                'Membership App: $appName',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              appName != null
                  ? 'You haven\'t added this membership card yet. Open the app to get started!'
                  : 'This mall doesn\'t have a membership app.',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (appName != null)
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                final launched = await AppLauncherService.launchApp(appName);
                if (!launched && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Unable to open $appName. Opening app store...'),
                      action: SnackBarAction(
                        label: 'Open Store',
                        onPressed: () =>
                            AppLauncherService.openAppStore(appName),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text('Open $appName'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _scanDeviceForApps() async {
    if (!Platform.isAndroid) {
      // Only Android supports scanning
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device scanning is only available on Android'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    setState(() {
      _isScanning = true;
    });

    try {
      // Show scanning dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Scanning device for membership apps...'),
              ],
            ),
          ),
        );
      }

      // Scan for configured apps and create placeholder cards
      final createdCards = await DeviceAppScanner.createCardsForDetectedApps(
        onlyIfNotExists: true,
      );

      // Close scanning dialog
      if (mounted) {
        Navigator.pop(context);
      }

      if (mounted) {
        if (createdCards.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No configured membership apps found on your device',
              ),
              backgroundColor: Colors.blue,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Found ${createdCards.length} membership app(s). Please add QR codes for each.',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close dialog if still open
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scanning device: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Let image_picker handle permission request automatically
      // It will show iOS native permission dialog if needed
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // Reduce quality slightly for faster processing
      );

      if (image != null && mounted) {
        // Navigate to add membership page with selected image
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddMembershipPage(
              selectedImage: image,
            ),
          ),
        );

        // Refresh if membership was added successfully
        if (result == true && mounted) {
          setState(() {});
        }
      } else {
        // User cancelled or permission was denied
        // Check if permission is permanently denied
        final status = await PermissionService.getPhotoLibraryStatus();
        if (status == PermissionStatus.permanentlyDenied && mounted) {
          // Show dialog with option to open settings
          await PermissionService.showPermissionDeniedDialog(context);
        }
      }
    } catch (e) {
      if (mounted) {
        // Check if error is related to permissions
        final status = await PermissionService.getPhotoLibraryStatus();
        if (status == PermissionStatus.permanentlyDenied) {
          await PermissionService.showPermissionDeniedDialog(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error picking image: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<Box<MembershipCard>>(
          valueListenable: MembershipService.getAllMembershipsBox(),
          builder: (context, box, widget) {
            final memberships = box.values.toList();

            // If no memberships, show empty state with Add button
            if (memberships.isEmpty) {
              return Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: InkWell(
                      onTap: _handleLocationTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            if (_isLoadingLocation)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.deepPurple,
                                  ),
                                ),
                              )
                            else
                              const Icon(
                                Icons.location_on,
                                size: 20,
                                color: Colors.deepPurple,
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _currentLocationText,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                  fontWeight: _nearestMallWithApp != null
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_nearestMallWithApp != null)
                              const Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.grey,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.card_membership,
                            size: 80,
                            color: Colors.deepPurple,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Welcome to HK Member All-in-One',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 32.0),
                            child: Text(
                              'Manage all your membership cards in one convenient place',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                          // Scan Device Button (Android only)
                          if (Platform.isAndroid) ...[
                            ElevatedButton.icon(
                              onPressed:
                                  _isScanning ? null : _scanDeviceForApps,
                              icon: _isScanning
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : const Icon(Icons.scanner),
                              label: Text(
                                  _isScanning ? 'Scanning...' : 'Scan Device'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          // Add Membership Button
                          ElevatedButton.icon(
                            onPressed:
                                _isLoading ? null : _pickImageFromGallery,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.add_photo_alternate),
                            label: Text(
                                _isLoading ? 'Loading...' : 'Add Membership'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            // Get filtered lists
            final nearest3MallApps = _getNearest3MallApps(memberships);
            final allMallApps = _getAllMallApps(memberships);
            final allFoodApps = _getAllFoodApps(memberships);

            // 4 Row Layout: GPS, Nearest 3 Malls, All Malls, All Foods
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: GPS
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: InkWell(
                      onTap: _handleLocationTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            if (_isLoadingLocation)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.deepPurple,
                                  ),
                                ),
                              )
                            else
                              const Icon(
                                Icons.location_on,
                                size: 20,
                                color: Colors.deepPurple,
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _currentLocationText,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                  fontWeight: _nearestMallWithApp != null
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_nearestMallWithApp != null)
                              const Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.grey,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Row 2: Nearest 3 Shopping Mall Apps (based on GPS)
                  _buildRow(
                    context: context,
                    title: 'Nearby Malls',
                    subtitle: 'Based on GPS',
                    memberships: nearest3MallApps,
                  ),
                  // Row 3: All Shopping Mall Apps
                  _buildRow(
                    context: context,
                    title: 'Shopping Malls',
                    subtitle: '${allMallApps.length} apps',
                    memberships: allMallApps,
                  ),
                  // Row 4: All Food Apps
                  _buildRow(
                    context: context,
                    title: 'Foods',
                    subtitle: '${allFoodApps.length} apps',
                    memberships: allFoodApps,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
