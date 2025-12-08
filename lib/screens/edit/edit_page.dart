import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/membership_card.dart';
import '../../services/membership_service.dart';
import '../../services/permission_service.dart';
import '../../utils/app_classifications.dart';
import 'add_membership_page.dart';
import 'edit_membership_dialog.dart';

class EditPage extends StatefulWidget {
  const EditPage({super.key});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  final ImagePicker _imagePicker = ImagePicker();
  String _searchQuery = '';
  String? _selectedClassification;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
        children: [
          // Header with title and filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Edit Memberships',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Filter by classification
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list),
                  onSelected: (value) {
                    setState(() {
                      _selectedClassification = value == 'All' ? null : value;
                    });
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'All',
                      child: Text('All Categories'),
                    ),
                    ...AppClassifications.allClassifications.map(
                      (classification) => PopupMenuItem(
                        value: classification,
                        child: Text(classification),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search memberships...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Filter chip
          if (_selectedClassification != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Chip(
                label: Text('Filter: $_selectedClassification'),
                onDeleted: () {
                  setState(() {
                    _selectedClassification = null;
                  });
                },
              ),
            ),
          // Memberships list
          Expanded(
            child: _buildMembershipsList(),
          ),
        ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewMembership,
        icon: const Icon(Icons.add),
        label: const Text('Add New'),
      ),
    );
  }

  Widget _buildMembershipsList() {
    return ValueListenableBuilder<Box<MembershipCard>>(
      valueListenable: MembershipService.getAllMembershipsBox(),
      builder: (context, box, widget) {
        List<MembershipCard> memberships = box.values.toList();

        // Apply search filter
        if (_searchQuery.isNotEmpty) {
          memberships = MembershipService.searchMemberships(_searchQuery);
        }

        // Apply classification filter
        if (_selectedClassification != null) {
          memberships = memberships
              .where((card) => card.classification == _selectedClassification)
              .toList();
        }

        if (memberships.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.card_membership_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty || _selectedClassification != null
                      ? 'No memberships found'
                      : 'No memberships yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _searchQuery.isNotEmpty || _selectedClassification != null
                      ? 'Try adjusting your filters'
                      : 'Tap the + button to add one',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: memberships.length,
          itemBuilder: (context, index) {
            final membership = memberships[index];
            return _buildMembershipCard(membership);
          },
        );
      },
    );
  }

  Widget _buildMembershipCard(MembershipCard membership) {
    IconData iconData;
    switch (membership.classification) {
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

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade100,
          child: Icon(iconData, color: Colors.deepPurple),
        ),
        title: Text(
          membership.appName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(membership.classification),
            Text(
              'QR Code: ${membership.qrCodeData.substring(0, membership.qrCodeData.length > 20 ? 20 : membership.qrCodeData.length)}...',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _editMembership(membership);
            } else if (value == 'delete') {
              _deleteMembership(membership);
            }
          },
        ),
        onTap: () => _editMembership(membership),
      ),
    );
  }

  Future<void> _addNewMembership() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddMembershipPage(
              selectedImage: image,
            ),
          ),
        );

        if (result == true && mounted) {
          setState(() {});
        }
      } else {
        final status = await PermissionService.getPhotoLibraryStatus();
        if (status == PermissionStatus.permanentlyDenied && mounted) {
          await PermissionService.showPermissionDeniedDialog(context);
        }
      }
    } catch (e) {
      if (mounted) {
        final status = await PermissionService.getPhotoLibraryStatus();
        if (status == PermissionStatus.permanentlyDenied) {
          await PermissionService.showPermissionDeniedDialog(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editMembership(MembershipCard membership) async {
    final result = await showDialog(
      context: context,
      builder: (context) => EditMembershipDialog(membership: membership),
    );

    if (result == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Membership updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _deleteMembership(MembershipCard membership) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Membership'),
        content: Text('Are you sure you want to delete "${membership.appName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await MembershipService.deleteMembership(membership.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${membership.appName}" deleted'),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() {});
      }
    }
  }
}

