import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/permission_service.dart';
import 'add_membership_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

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
        if (result == true) {
          // You can refresh the home page here if needed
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
      appBar: AppBar(
        title: const Text('HK Member All-in-One'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: Center(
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
    );
  }
}
