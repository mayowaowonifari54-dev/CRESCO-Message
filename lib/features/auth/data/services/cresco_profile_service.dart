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

    if (existingProfile.exists) {
      final existingData = existingProfile.data();

      final existingCrescoId =
          existingData?['crescoId'] as String?;

      if (existingCrescoId != null && existingCrescoId.isNotEmpty) {
        return existingCrescoId;
      }

      throw StateError(
        'A CRESCO profile already exists but has no CRESCO ID.',
      );
    }

    final age = _calculateAge(dateOfBirth);
    final ageCategory = _getAgeCategory(age);

    String? reservedCrescoId;

    for (var attempt = 0; attempt < 10; attempt++) {
      final crescoId = _generateCrescoId();
      final idReference = _crescoIds.doc(crescoId);

      try {
        /*
         * This is intentionally a normal set().
         *
         * The Firestore rules allow CREATE but not UPDATE for
         * cresco_ids. Therefore an existing CRESCO ID cannot be
         * overwritten by another account.
         */
        await idReference.set({
          'crescoId': crescoId,
          'uid': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });

        reservedCrescoId = crescoId;
        break;
      } on FirebaseException catch (error) {
        /*
         * Permission denied here means the generated ID could not
         * be created. Generate another ID and try again.
         */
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

    final now = FieldValue.serverTimestamp();

    try {
      await profileReference.set({
        'uid': user.uid,
        'crescoId': reservedCrescoId,
        'displayName': displayName.trim(),
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'age': age,
        'ageCategory': ageCategory,
        'guardianRequired': age < 20,
        'guardianStatus': age < 20 ? 'required' : 'not_required',
        'profileComplete': age >= 20,
        'createdAt': now,
        'updatedAt': now,
      });

      return reservedCrescoId;
    } catch (error) {
      /*
       * If profile creation fails after the ID was reserved,
       * attempt to clean up the reservation.
       */
      try {
        await _crescoIds.doc(reservedCrescoId).delete();
      } catch (_) {
        // Ignore cleanup failure.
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
        (today.month == dateOfBirth.month &&
            today.day >= dateOfBirth.day);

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