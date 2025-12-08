import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/qr_service.dart';
import '../../services/membership_service.dart';
import '../../utils/default_apps.dart';
import '../../utils/app_classifications.dart';

class AddMembershipPage extends StatefulWidget {
  final XFile? selectedImage;
  final String? qrCodeData;

  const AddMembershipPage({
    super.key,
    this.selectedImage,
    this.qrCodeData,
  });

  @override
  State<AddMembershipPage> createState() => _AddMembershipPageState();
}

class _AddMembershipPageState extends State<AddMembershipPage> {
  final _formKey = GlobalKey<FormState>();
  final _appNameController = TextEditingController();
  String _selectedClassification = AppClassifications.other;
  String? _extractedQRCode;
  bool _isLoading = false;
  bool _qrExtracted = false;

  @override
  void initState() {
    super.initState();
    _extractQRCode();
  }

  Future<void> _extractQRCode() async {
    if (widget.qrCodeData != null) {
      setState(() {
        _extractedQRCode = widget.qrCodeData;
        _qrExtracted = true;
      });
      return;
    }

    if (widget.selectedImage != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        final qrData =
            await QRService.extractQRCodeFromXFile(widget.selectedImage!);
        setState(() {
          _extractedQRCode = qrData;
          _qrExtracted = true;
          _isLoading = false;
        });

        // Try to auto-detect app name from QR code data
        if (qrData != null && _appNameController.text.isEmpty) {
          _tryAutoDetectAppName(qrData);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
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
  }

  void _tryAutoDetectAppName(String qrData) {
    // Simple heuristic: check if QR data contains any app name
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

  Future<void> _saveMembership() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_extractedQRCode == null || _extractedQRCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image with a QR code'),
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
        qrCodeData: _extractedQRCode!,
        classification: _selectedClassification,
        qrCodeImagePath: widget.selectedImage?.path,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Membership added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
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

  @override
  void dispose() {
    _appNameController.dispose();
    super.dispose();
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
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Add Membership',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Selected Image Preview
                      if (widget.selectedImage != null)
                        Container(
                          height: 200,
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(widget.selectedImage!.path),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),

                      // QR Code Extraction Status
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_qrExtracted)
                        Card(
                          color: _extractedQRCode != null
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Icon(
                                  _extractedQRCode != null
                                      ? Icons.check_circle
                                      : Icons.error,
                                  color: _extractedQRCode != null
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _extractedQRCode != null
                                        ? 'QR code extracted successfully'
                                        : 'No QR code found in image',
                                    style: TextStyle(
                                      color: _extractedQRCode != null
                                          ? Colors.green.shade900
                                          : Colors.red.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 24),

                      // App Name Field
                      TextFormField(
                        controller: _appNameController,
                        decoration: const InputDecoration(
                          labelText: 'App Name',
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
                          // Auto-update classification if app name matches default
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
                          labelText: 'Classification',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: AppClassifications.allClassifications
                            .map((classification) {
                          IconData iconData;
                          switch (classification) {
                            case 'Mall & Shopping':
                              iconData = Icons.shopping_bag;
                              break;
                            case 'Dining & Food':
                              iconData = Icons.restaurant;
                              break;
                            case 'Fashion & Dressing':
                              iconData = Icons.checkroom;
                              break;
                            case 'Supermarket':
                              iconData = Icons.store;
                              break;
                            case 'Convenience Store':
                              iconData = Icons.local_convenience_store;
                              break;
                            case 'Pharmacy & Health':
                              iconData = Icons.local_pharmacy;
                              break;
                            case 'Entertainment':
                              iconData = Icons.movie;
                              break;
                            case 'Transport':
                              iconData = Icons.directions_transit;
                              break;
                            default:
                              iconData = Icons.category;
                          }
                          return DropdownMenuItem(
                            value: classification,
                            child: Row(
                              children: [
                                Icon(iconData),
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

                      // QR Code Data Display (if extracted)
                      if (_extractedQRCode != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'QR Code Data:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SelectableText(
                                  _extractedQRCode!,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),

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
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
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
            ),
          ],
        ),
      ),
    );
  }
}
