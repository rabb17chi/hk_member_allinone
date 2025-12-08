import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/permission_service.dart';
import '../../services/preferences_service.dart';
import '../../services/membership_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _tapBehavior = 'qr_code'; // Will be loaded in initState

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final behavior = await PreferencesService.getTapBehavior();
    setState(() {
      _tapBehavior = behavior;
    });
  }

  Future<void> _updateTapBehavior(String behavior) async {
    await PreferencesService.setTapBehavior(behavior);
    setState(() {
      _tapBehavior = behavior;
    });
  }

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

  void _showTapBehaviorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tap Membership Card Behavior'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Show QR Code'),
              subtitle: const Text('Display QR code dialog (Default)'),
              value: 'qr_code',
              groupValue: _tapBehavior,
              onChanged: (value) {
                if (value != null) {
                  _updateTapBehavior(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Open App'),
              subtitle: const Text('Launch the membership app directly'),
              value: 'open_app',
              groupValue: _tapBehavior,
              onChanged: (value) {
                if (value != null) {
                  _updateTapBehavior(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _showResetDialog() async {
    if (!mounted) return;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: const Text('Reset Preferences'),
              subtitle: const Text('Reset all app settings to default'),
              onTap: () => Navigator.pop(context, 'preferences'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Delete All Membership Cards'),
              subtitle: const Text('Permanently delete all membership cards'),
              onTap: () => Navigator.pop(context, 'memberships'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.orange),
              title: const Text('Reset Everything'),
              subtitle: const Text('Reset preferences and delete all cards'),
              onTap: () => Navigator.pop(context, 'everything'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (result == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          result == 'preferences'
              ? 'Reset Preferences?'
              : result == 'memberships'
                  ? 'Delete All Membership Cards?'
                  : 'Reset Everything?',
        ),
        content: Text(
          result == 'preferences'
              ? 'This will reset all app settings to their default values. This action cannot be undone.'
              : result == 'memberships'
                  ? 'This will permanently delete all your membership cards. This action cannot be undone.'
                  : 'This will reset all preferences and delete all membership cards. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      if (result == 'preferences' || result == 'everything') {
        await PreferencesService.resetAllPreferences();
        await _loadPreferences(); // Reload preferences
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Preferences reset successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (result == 'memberships' || result == 'everything') {
        await MembershipService.clearAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All membership cards deleted'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

                  // Behavior Section
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Behavior',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.touch_app),
                    title: const Text('Tap Membership Card'),
                    subtitle: Text(
                      _tapBehavior == 'qr_code'
                          ? 'Show QR Code (Default)'
                          : 'Open App',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showTapBehaviorDialog(),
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

                  const Divider(),

                  // Reset Section
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.refresh, color: Colors.orange),
                    title: const Text('Reset Options'),
                    subtitle:
                        const Text('Reset preferences or delete all data'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showResetDialog,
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
