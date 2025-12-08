import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/membership_card.dart';
import '../../services/permission_service.dart';
import '../../services/membership_service.dart';
import '../../widgets/membership_card_widget.dart';
import '../edit/add_membership_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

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
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 20,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'XXX Shopping Mall',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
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

            // If memberships exist, show grid/list
            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 20,
                        color: Colors.deepPurple,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'XXX Shopping Mall',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                // Cards List
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: memberships.map((membership) {
                        return SizedBox(
                          width: (MediaQuery.of(context).size.width - 32) / 2,
                          child: MembershipCardWidget(
                            membership: membership,
                            onTap: () => _showQRCodeDialog(context, membership),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      // FloatingActionButton only shows when there are NO memberships
      floatingActionButton: ValueListenableBuilder<Box<MembershipCard>>(
        valueListenable: MembershipService.getAllMembershipsBox(),
        builder: (context, box, widget) {
          // Hide button if there are memberships
          if (box.isNotEmpty) {
            return const SizedBox.shrink();
          }

          // Show button only when empty
          return FloatingActionButton.extended(
            onPressed: _isLoading ? null : _pickImageFromGallery,
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.add_photo_alternate),
            label: Text(_isLoading ? 'Loading...' : 'Add Membership'),
          );
        },
      ),
    );
  }
}
