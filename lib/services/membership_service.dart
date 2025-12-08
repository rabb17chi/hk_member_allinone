  import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/membership_card.dart';
import '../utils/default_apps.dart';

class MembershipService {
  static const String _boxName = 'membership_cards';
  static Box<MembershipCard>? _box;

  /// Initialize Hive and open the membership cards box
  /// Note: Hive.initFlutter() should be called in main.dart before calling this
  static Future<void> init() async {
    try {
      // Register adapter
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(MembershipCardAdapter());
      }

      // Open box (lazy: only opens when first accessed)
      if (_box == null || !_box!.isOpen) {
        _box = await Hive.openBox<MembershipCard>(_boxName);
      }
    } catch (e) {
      // If box opening fails, try to delete and recreate
      try {
        await Hive.deleteBoxFromDisk(_boxName);
        _box = await Hive.openBox<MembershipCard>(_boxName);
      } catch (e2) {
        // If still fails, log error but don't crash
        print('Error initializing membership service: $e2');
      }
    }
  }

  /// Get the Hive box as ValueListenable for reactive UI updates
  static ValueListenable<Box<MembershipCard>> getAllMembershipsBox() {
    if (_box == null) {
      // Return a dummy box if not initialized
      // This shouldn't happen in normal flow
      throw Exception('MembershipService not initialized. Call init() first.');
    }
    return _box!.listenable();
  }

  /// Get all membership cards
  static List<MembershipCard> getAllMemberships() {
    if (_box == null) return [];
    return _box!.values.toList();
  }

  /// Get membership card by ID
  static MembershipCard? getMembershipById(String id) {
    if (_box == null) return null;
    return _box!.values.firstWhere(
      (card) => card.id == id,
      orElse: () => throw StateError('Membership not found'),
    );
  }

  /// Add a new membership card
  /// [qrCodeData] can be empty for placeholder cards (user will add QR code later)
  static Future<void> addMembership({
    required String appName,
    required String qrCodeData, // Can be empty string for placeholders
    String? classification,
    String? qrCodeImagePath,
  }) async {
    if (_box == null || !_box!.isOpen) {
      await init();
    }

    if (_box == null) {
      throw Exception('Failed to initialize membership storage');
    }

    final now = DateTime.now();
    final card = MembershipCard(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      appName: appName,
      qrCodeData: qrCodeData,
      classification:
          classification ?? DefaultApps.getClassificationForApp(appName),
      qrCodeImagePath: qrCodeImagePath,
      createdAt: now,
      updatedAt: now,
    );

    await _box!.add(card);
  }

  /// Update an existing membership card
  static Future<void> updateMembership(MembershipCard card) async {
    if (_box == null) return;

    final updatedCard = card.copyWith();
    final index = _box!.values.toList().indexWhere((c) => c.id == card.id);

    if (index != -1) {
      await _box!.putAt(index, updatedCard);
    }
  }

  /// Delete a membership card
  static Future<void> deleteMembership(String id) async {
    if (_box == null) return;

    final index = _box!.values.toList().indexWhere((c) => c.id == id);
    if (index != -1) {
      await _box!.deleteAt(index);
    }
  }

  /// Get memberships by classification
  static List<MembershipCard> getMembershipsByClassification(
      String classification) {
    if (_box == null) return [];
    return _box!.values
        .where((card) => card.classification == classification)
        .toList();
  }

  /// Search memberships by app name
  static List<MembershipCard> searchMemberships(String query) {
    if (_box == null) return [];
    if (query.isEmpty) return getAllMemberships();

    final lowerQuery = query.toLowerCase();
    return _box!.values
        .where((card) =>
            card.appName.toLowerCase().contains(lowerQuery) ||
            card.classification.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Get count of memberships
  static int getMembershipCount() {
    if (_box == null) return 0;
    return _box!.length;
  }

  /// Clear all memberships (use with caution)
  static Future<void> clearAll() async {
    if (_box == null) return;
    await _box!.clear();
  }

  /// Close the box (usually not needed, but useful for testing)
  static Future<void> close() async {
    if (_box != null) {
      await _box!.close();
      _box = null;
    }
  }
}
