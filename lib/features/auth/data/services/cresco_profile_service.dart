
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CrescoProfileService {
  CrescoProfileService._();

  static final CrescoProfileService instance = CrescoProfileService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('cresco_profiles');

  CollectionReference<Map<String, dynamic>> get _crescoIds =>
      _firestore.collection('cresco_ids');

  Future<String> createProfile({
    required User user,
    required String displayName,
    required DateTime dateOfBirth,
  }) async {
    final profileReference = _profiles.doc(user.uid);
    final existingProfile = await profileReference.get();

    final age = _calculateAge(dateOfBirth);
    final ageCategory = _getAgeCategory(age);
    final trimmedName = displayName.trim();

    if (existingProfile.exists) {
      final existingData = existingProfile.data();
      final existingCrescoId = existingData?['crescoId'] as String?;

      if (existingCrescoId == null || existingCrescoId.isEmpty) {
        throw StateError(
          'A CRESCO profile already exists but has no CRESCO ID. '
          'Please contact support.',
        );
      }

      // Update the existing profile without generating a new CRESCO ID.
      // Completing account setup is separate from guardian verification.
      await profileReference.set({
        'uid': user.uid,
        'crescoId': existingCrescoId,
        'displayName': trimmedName,
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'age': age,
        'ageCategory': ageCategory,
        'guardianRequired': age < 20,
        'guardianStatus': age < 20
            ? (existingData?['guardianStatus'] == 'verified'
                ? 'verified'
                : 'required')
            : 'not_required',
        'profileComplete': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return existingCrescoId;
    }

    String? reservedCrescoId;

    for (var attempt = 0; attempt < 10; attempt++) {
      final crescoId = _generateCrescoId();
      final idReference = _crescoIds.doc(crescoId);

      try {
        await idReference.set({
          'crescoId': crescoId,
          'uid': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        reservedCrescoId = crescoId;
        break;
      } on FirebaseException catch (error) {
        if (error.code == 'permission-denied') {
          continue;
        }

        rethrow;
      }
    }

    if (reservedCrescoId == null) {
      throw StateError(
        'Unable to generate a unique CRESCO ID. Please try again.',
      );
    }

    try {
      await profileReference.set({
        'uid': user.uid,
        'crescoId': reservedCrescoId,
        'displayName': trimmedName,
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'age': age,
        'ageCategory': ageCategory,
        'guardianRequired': age < 20,
        'guardianStatus': age < 20 ? 'required' : 'not_required',
        // Setup is complete even when a separate guardian step is required.
        'profileComplete': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return reservedCrescoId;
    } catch (_) {
      // Best-effort cleanup if profile creation fails after ID reservation.
      try {
        await _crescoIds.doc(reservedCrescoId).delete();
      } catch (_) {
        // Preserve the original profile-creation error.
      }

      rethrow;
    }
  }

  String _generateCrescoId() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();

    final code = List.generate(
      8,
      (_) => characters[random.nextInt(characters.length)],
    ).join();

    return 'CR-$code';
  }

  int _calculateAge(DateTime dateOfBirth) {
    final today = DateTime.now();
    var age = today.year - dateOfBirth.year;

    final birthdayHasPassed =
        today.month > dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day >= dateOfBirth.day);

    if (!birthdayHasPassed) {
      age--;
    }

    return age;
  }

  String _getAgeCategory(int age) {
    if (age >= 2 && age <= 12) {
      return 'child';
    }

    if (age >= 13 && age <= 19) {
      return 'teen';
    }

    if (age >= 20) {
      return 'adult';
    }

    return 'under_2';
  }
}
