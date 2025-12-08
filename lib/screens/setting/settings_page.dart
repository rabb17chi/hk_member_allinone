import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io' show Platform;
import '../../services/permission_service.dart';
import '../../services/preferences_service.dart';
import '../../services/app_launcher_service.dart';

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

  void _showConfiguredAppsDialog() {
    final apps = AppLauncherService.getAllConfiguredApps();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configured Membership Apps'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final appName = apps[index];
              final appInfo = AppLauncherService.getAppInfo(appName);
              if (appInfo == null) return const SizedBox.shrink();
              
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(
                    appName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (Platform.isAndroid)
                        Text('Package: ${appInfo.androidPackageName}'),
                      if (Platform.isIOS)
                        Text('Scheme: ${appInfo.iosDeepLink}'),
                      const SizedBox(height: 4),
                      Text(
                        Platform.isAndroid
                            ? 'Play Store'
                            : 'App Store',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.open_in_new, size: 18),
                    onPressed: () {
                      AppLauncherService.openAppStore(appName);
                    },
                    tooltip: 'Open in Store',
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPackageNameHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Find Package Name'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (Platform.isAndroid) ...[
                const Text(
                  'Android Package Name:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text('Method 1: From Google Play Store URL'),
                const SizedBox(height: 4),
                const Text(
                  '1. Open Google Play Store\n'
                  '2. Search for the app\n'
                  '3. Open the app page\n'
                  '4. Look at the URL:\n'
                  '   play.google.com/store/apps/details?id=PACKAGE_NAME\n'
                  '   The part after "id=" is the package name',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text('Method 2: Using ADB (for developers)'),
                const SizedBox(height: 4),
                const Text(
                  'adb shell pm list packages | grep -i appname',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    backgroundColor: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Method 3: Use Package Name Viewer App'),
                const SizedBox(height: 4),
                const Text(
                  'Install "Package Name Viewer" from Play Store to see all installed app package names.',
                  style: TextStyle(fontSize: 12),
                ),
              ] else ...[
                const Text(
                  'iOS URL Scheme:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text('Method 1: Check App Documentation'),
                const SizedBox(height: 4),
                const Text(
                  'Most apps document their URL schemes in their developer documentation or support pages.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text('Method 2: Contact App Developer'),
                const SizedBox(height: 4),
                const Text(
                  'Contact the app developer or check their support page for URL scheme information.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                const Text('Method 3: Common Format'),
                const SizedBox(height: 4),
                const Text(
                  'Most apps use their app name as the scheme:\n'
                  'Example: "thepoint://" for The Point app',
                  style: TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Note: To add new apps, you need to edit the code in app_launcher_service.dart',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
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

                  // Configured Apps Section
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Configured Apps',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.apps),
                    title: const Text('View Configured Apps'),
                    subtitle: Text(
                      '${AppLauncherService.getAllConfiguredApps().length} apps configured',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showConfiguredAppsDialog,
                  ),
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: const Text('How to Find Package Name'),
                    subtitle: const Text('Learn how to find app package names'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showPackageNameHelpDialog,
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
