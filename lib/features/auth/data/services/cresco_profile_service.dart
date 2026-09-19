import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CrescoProfileService {
  CrescoProfileService._();

  static final CrescoProfileService instance = CrescoProfileService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('cresco_profiles');

  Future<String> createProfile({
    required User user,
    required String displayName,
    required DateTime dateOfBirth,
  }) async {
    final existingProfile = await _profiles.doc(user.uid).get();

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

    final crescoId = await _generateUniqueCrescoId();

    final now = FieldValue.serverTimestamp();

    await _profiles.doc(user.uid).set({
      'uid': user.uid,
      'crescoId': crescoId,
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

    return crescoId;
  }

  Future<String> _generateUniqueCrescoId() async {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

    final random = Random.secure();

    for (var attempt = 0; attempt < 10; attempt++) {
      final code = List.generate(
        8,
        (_) => characters[random.nextInt(characters.length)],
      ).join();

      final crescoId = 'CR-$code';

      final existing = await _profiles
          .where('crescoId', isEqualTo: crescoId)
          .limit(1)
          .get();

      if (existing.docs.isEmpty) {
        return crescoId;
      }
    }

    throw StateError(
      'Unable to generate a unique CRESCO ID. Please try again.',
    );
  }

  int _calculateAge(DateTime dateOfBirth) {
    final today = DateTime.now();

    var age = today.year - dateOfBirth.year;

    final birthdayHasPassed = today.month > dateOfBirth.month ||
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