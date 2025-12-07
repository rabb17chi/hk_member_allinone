import 'package:hive/hive.dart';

part 'membership_card.g.dart';

@HiveType(typeId: 0)
class MembershipCard extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String appName;

  @HiveField(2)
  String qrCodeData;

  @HiveField(3)
  String classification;

  @HiveField(4)
  String? qrCodeImagePath; // Optional: path to the original QR code image

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  MembershipCard({
    required this.id,
    required this.appName,
    required this.qrCodeData,
    required this.classification,
    this.qrCodeImagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create a copy with method for updates
  MembershipCard copyWith({
    String? appName,
    String? qrCodeData,
    String? classification,
    String? qrCodeImagePath,
  }) {
    return MembershipCard(
      id: id,
      appName: appName ?? this.appName,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      classification: classification ?? this.classification,
      qrCodeImagePath: qrCodeImagePath ?? this.qrCodeImagePath,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

