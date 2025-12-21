import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/membership_card.dart';
import '../../services/qr_service.dart';
import '../../services/membership_service.dart';
import '../../utils/default_apps.dart';
import '../../utils/app_classifications.dart';
import '../../widgets/qr_code_generator_widget.dart';

class EditMembershipPage extends StatefulWidget {
  final MembershipCard membership;

  const EditMembershipPage({
    super.key,
    required this.membership,
  });

  @override
  State<EditMembershipPage> createState() => _EditMembershipPageState();
}

class _EditMembershipPageState extends State<EditMembershipPage> {
  final _formKey = GlobalKey<FormState>();
  final _appNameController = TextEditingController();
  final _qrCodeDataController = TextEditingController();

  String _selectedClassification = AppClassifications.other;
  String? _qrCodeData;
  File? _selectedImage;
  bool _isLoading = false;
  bool _isExtractingQR = false;
  int _selectedTab = 0; // 0: Manual Entry, 1: Image Upload, 2: Generate QR

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing data
    _appNameController.text = widget.membership.appName;
    _selectedClassification = widget.membership.classification;
    _qrCodeData = widget.membership.qrCodeData;
    _qrCodeDataController.text = widget.membership.qrCodeData;

    // If there's an existing image path, try to load it
    if (widget.membership.qrCodeImagePath != null) {
      final imageFile = File(widget.membership.qrCodeImagePath!);
      if (imageFile.existsSync()) {
        _selectedImage = imageFile;
      }
    }
  }

  @override
  void dispose() {
    _appNameController.dispose();
    _qrCodeDataController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _isExtractingQR = true;
        });

        // Extract QR code from image
        try {
          final qrData = await QRService.extractQRCodeFromXFile(image);
          setState(() {
            _qrCodeData = qrData;
            _isExtractingQR = false;
            if (qrData != null) {
              _qrCodeDataController.text = qrData;
            }
          });

          // Try to auto-detect app name
          if (qrData != null && _appNameController.text.isEmpty) {
            _tryAutoDetectAppName(qrData);
          }

          if (qrData == null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No QR code found in image'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        } catch (e) {
          setState(() {
            _isExtractingQR = false;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error extracting QR code: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _tryAutoDetectAppName(String qrData) {
    for (final appName in DefaultApps.allAppNames) {
      if (qrData.toLowerCase().contains(appName.toLowerCase())) {
        setState(() {
          _appNameController.text = appName;
          _selectedClassification =
              DefaultApps.getClassificationForApp(appName);
        });
        break;
      }
    }
  }

  void _generateQRFromText() {
    final text = _qrCodeDataController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter text to generate QR code'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    setState(() {
      _qrCodeData = text;
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Get QR code data from the appropriate source
    String? finalQrData;
    if (_selectedTab == 0) {
      // Manual entry
      finalQrData = _qrCodeDataController.text.trim();
    } else if (_selectedTab == 1) {
      // Image upload
      finalQrData = _qrCodeData;
    } else if (_selectedTab == 2) {
      // Generated QR
      finalQrData = _qrCodeDataController.text.trim();
    }

    if (finalQrData == null || finalQrData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide QR code data'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedCard = widget.membership.copyWith(
        appName: _appNameController.text.trim(),
        qrCodeData: finalQrData,
        classification: _selectedClassification,
        qrCodeImagePath: _selectedImage?.path,
      );

      await MembershipService.updateMembership(updatedCard);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Membership updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating membership: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  IconData _getClassificationIcon(String classification) {
    switch (classification) {
      case AppClassifications.mallShopping:
        return Icons.shopping_bag;
      case AppClassifications.dining:
        return Icons.restaurant;
      case AppClassifications.fashion:
        return Icons.checkroom;
      case AppClassifications.supermarket:
        return Icons.store;
      case AppClassifications.convenience:
        return Icons.local_convenience_store;
      case AppClassifications.pharmacy:
        return Icons.local_pharmacy;
      case AppClassifications.entertainment:
        return Icons.movie;
      case AppClassifications.transport:
        return Icons.directions_transit;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Membership'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // App Name Field
                    TextFormField(
                      controller: _appNameController,
                      decoration: const InputDecoration(
                        labelText: 'App Name *',
                        hintText: 'e.g., The Point, yuu, MoneyBack',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.apps),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an app name';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        final classification =
                            DefaultApps.getClassificationForApp(value.trim());
                        if (classification != AppClassifications.other) {
                          setState(() {
                            _selectedClassification = classification;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Classification Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedClassification,
                      decoration: const InputDecoration(
                        labelText: 'Classification *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: AppClassifications.allClassifications
                          .map((classification) {
                        return DropdownMenuItem(
                          value: classification,
                          child: Row(
                            children: [
                              Icon(_getClassificationIcon(classification)),
                              const SizedBox(width: 8),
                              Text(classification),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedClassification = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    // Tab-specific content
                    _buildManualEntryTab(),
                    const SizedBox(height: 24),
                    // Save Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualEntryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Edit QR Code Data',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _qrCodeDataController,
          decoration: const InputDecoration(
            labelText: 'QR Code Data *',
            hintText: 'Paste or type QR code data here...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.qr_code_scanner),
          ),
          maxLines: 2,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter QR code data';
            }
            return null;
          },
          onChanged: (value) {
            setState(() {
              _qrCodeData = value.trim();
            });
          },
        ),
        if (_qrCodeData != null && _qrCodeData!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preview:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: QRCodeGeneratorWidget(
                      data: _qrCodeData!,
                      size: 150.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
