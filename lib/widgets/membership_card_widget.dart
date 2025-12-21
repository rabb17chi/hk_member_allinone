import 'package:flutter/material.dart';
import '../models/membership_card.dart';

class MembershipCardWidget extends StatelessWidget {
  final MembershipCard membership;
  final VoidCallback? onTap;

  const MembershipCardWidget({
    super.key,
    required this.membership,
    this.onTap,
  });

  // IconData _getClassificationIcon(String classification) {
  //   switch (classification) {
  //     case 'Mall & Shopping':
  //       return Icons.shopping_bag;
  //     case 'Dining & Food':
  //       return Icons.restaurant;
  //     case 'Fashion & Dressing':
  //       return Icons.checkroom;
  //     case 'Supermarket':
  //       return Icons.store;
  //     case 'Convenience Store':
  //       return Icons.local_convenience_store;
  //     case 'Pharmacy & Health':
  //       return Icons.local_pharmacy;
  //     case 'Entertainment':
  //       return Icons.movie;
  //     case 'Transport':
  //       return Icons.directions_transit;
  //     default:
  //       return Icons.category;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // App Name and Classification
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          membership.appName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
