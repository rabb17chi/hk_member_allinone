// import 'package:flutter/material.dart';
// import '../../models/membership_card.dart';
// import '../../services/membership_service.dart';
// import '../../utils/app_classifications.dart';
// import '../../utils/default_apps.dart';

// class EditMembershipDialog extends StatefulWidget {
//   final MembershipCard membership;

//   const EditMembershipDialog({
//     super.key,
//     required this.membership,
//   });

//   @override
//   State<EditMembershipDialog> createState() => _EditMembershipDialogState();
// }

// class _EditMembershipDialogState extends State<EditMembershipDialog> {
//   late TextEditingController _appNameController;
//   late String _selectedClassification;
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _appNameController = TextEditingController(text: widget.membership.appName);
//     _selectedClassification = widget.membership.classification;
//   }

//   @override
//   void dispose() {
//     _appNameController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveChanges() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     final updatedCard = widget.membership.copyWith(
//       appName: _appNameController.text.trim(),
//       classification: _selectedClassification,
//     );

//     await MembershipService.updateMembership(updatedCard);

//     if (mounted) {
//       Navigator.pop(context, true);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Text('Edit Membership'),
//       content: SingleChildScrollView(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // App Name Field
//               TextFormField(
//                 controller: _appNameController,
//                 decoration: const InputDecoration(
//                   labelText: 'App Name',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.apps),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.trim().isEmpty) {
//                     return 'Please enter an app name';
//                   }
//                   return null;
//                 },
//                 onChanged: (value) {
//                   // Auto-update classification if app name matches default
//                   final classification = DefaultApps.getClassificationForApp(value.trim());
//                   if (classification != AppClassifications.other) {
//                     setState(() {
//                       _selectedClassification = classification;
//                     });
//                   }
//                 },
//               ),
//               const SizedBox(height: 16),

//               // Classification Dropdown
//               DropdownButtonFormField<String>(
//                 value: _selectedClassification,
//                 decoration: const InputDecoration(
//                   labelText: 'Classification',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.category),
//                 ),
//                 items: AppClassifications.allClassifications.map((classification) {
//                   IconData iconData;
//                   switch (classification) {
//                     case 'Mall & Shopping':
//                       iconData = Icons.shopping_bag;
//                       break;
//                     case 'Dining & Food':
//                       iconData = Icons.restaurant;
//                       break;
//                     case 'Fashion & Dressing':
//                       iconData = Icons.checkroom;
//                       break;
//                     case 'Supermarket':
//                       iconData = Icons.store;
//                       break;
//                     case 'Convenience Store':
//                       iconData = Icons.local_convenience_store;
//                       break;
//                     case 'Pharmacy & Health':
//                       iconData = Icons.local_pharmacy;
//                       break;
//                     case 'Entertainment':
//                       iconData = Icons.movie;
//                       break;
//                     case 'Transport':
//                       iconData = Icons.directions_transit;
//                       break;
//                     default:
//                       iconData = Icons.category;
//                   }
//                   return DropdownMenuItem(
//                     value: classification,
//                     child: Row(
//                       children: [
//                         Icon(iconData, size: 20),
//                         const SizedBox(width: 8),
//                         Text(classification),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   if (value != null) {
//                     setState(() {
//                       _selectedClassification = value;
//                     });
//                   }
//                 },
//               ),
//               const SizedBox(height: 16),

//               // QR Code Data Display
//               Card(
//                 color: Colors.grey.shade100,
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'QR Code Data:',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 12,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       SelectableText(
//                         widget.membership.qrCodeData,
//                         style: const TextStyle(
//                           fontFamily: 'monospace',
//                           fontSize: 11,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('Cancel'),
//         ),
//         ElevatedButton(
//           onPressed: _saveChanges,
//           child: const Text('Save'),
//         ),
//       ],
//     );
//   }
// }
