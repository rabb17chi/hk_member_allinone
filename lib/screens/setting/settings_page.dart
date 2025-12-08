import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/permission_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<void> _showPermissionsDialog() async {
    // Check current permission statuses
    final photoStatus = await PermissionService.getPhotoLibraryStatus();
    final locationStatus = await PermissionService.getLocationStatus();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Permissions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This app requires the following permissions to function properly:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            // GPS / Location Permission
            _buildPermissionRow(
              icon: Icons.location_on,
              title: 'GPS / Location',
              description: 'Required to show nearby shops and malls',
              isGranted: locationStatus == PermissionStatus.granted,
            ),
            const SizedBox(height: 16),
            // Gallery Permission
            _buildPermissionRow(
              icon: Icons.photo_library,
              title: 'Gallery',
              description: 'Required to select QR code images from your albums',
              isGranted: photoStatus == PermissionStatus.granted ||
                  photoStatus == PermissionStatus.limited,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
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

  Widget _buildPermissionRow({
    required IconData icon,
    required String title,
    required String description,
    required bool isGranted,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 24,
          color: Colors.deepPurple,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    isGranted ? Icons.check_circle : Icons.cancel,
                    color: isGranted ? Colors.green : Colors.red,
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: ListView(
                children: [
                  // App Info Section
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'App Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('App Version'),
                    subtitle: const Text('1.0.0'),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('About'),
                    subtitle: const Text('HK Member All-in-One'),
                    onTap: () {},
                  ),

                  const Divider(),

                  // Permissions Section
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Permissions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text('App Permissions'),
                    subtitle: const Text('View and manage app permissions'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showPermissionsDialog,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
