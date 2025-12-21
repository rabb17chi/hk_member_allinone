import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/qr_service.dart';
import '../../services/membership_service.dart';
import '../../utils/default_apps.dart';
import '../../utils/app_classifications.dart';
import '../../widgets/qr_code_generator_widget.dart';

class NewMembershipPage extends StatefulWidget {
  const NewMembershipPage({super.key});

  @override
  State<NewMembershipPage> createState() => _NewMembershipPageState();
}

class _NewMembershipPageState extends State<NewMembershipPage> {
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

  Future<void> _saveMembership() async {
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
      await MembershipService.addMembership(
        appName: _appNameController.text.trim(),
        qrCodeData: finalQrData,
        classification: _selectedClassification,
        qrCodeImagePath: _selectedImage?.path,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Membership added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving membership: $e'),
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
        title: const Text('Add New Membership'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Tab Selector
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton(
                      index: 0,
                      icon: Icons.edit,
                      label: 'Manual',
                    ),
                  ),
                  Expanded(
                    child: _buildTabButton(
                      index: 1,
                      icon: Icons.image,
                      label: 'Image',
                    ),
                  ),
                  Expanded(
                    child: _buildTabButton(
                      index: 2,
                      icon: Icons.qr_code,
                      label: 'Generate',
                    ),
                  ),
                ],
              ),
            ),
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
                    _buildTabContent(),
                    const SizedBox(height: 24),
                    // Save Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveMembership,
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
                              'Save Membership',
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

  Widget _buildTabButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey.shade700,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildManualEntryTab();
      case 1:
        return _buildImageUploadTab();
      case 2:
        return _buildGenerateQRTab();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildManualEntryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Enter QR Code Data',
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
          maxLines: 5,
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

  Widget _buildImageUploadTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Upload QR Code Image',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (_selectedImage == null)
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(
                  color: Colors.grey.shade300, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to select image',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Stack(
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _selectedImage = null;
                      _qrCodeData = null;
                      _qrCodeDataController.clear();
                    });
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        if (_isExtractingQR)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_qrCodeData != null) ...[
          const SizedBox(height: 16),
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'QR code extracted successfully',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _qrCodeData!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

  Widget _buildGenerateQRTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Generate QR Code from Text',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _qrCodeDataController,
          decoration: const InputDecoration(
            labelText: 'Enter Text *',
            hintText: 'Enter any text, URL, or data to generate QR code...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.text_fields),
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter text to generate QR code';
            }
            return null;
          },
          onChanged: (value) {
            setState(() {
              _qrCodeData = value.trim();
            });
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _generateQRFromText,
          icon: const Icon(Icons.qr_code),
          label: const Text('Generate QR Code'),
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
                    'Generated QR Code:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: QRCodeGeneratorWidget(
                      data: _qrCodeData!,
                      size: 200.0,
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
