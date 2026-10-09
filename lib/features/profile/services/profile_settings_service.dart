import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileSettingsService {
  ProfileSettingsService._();

  static final ProfileSettingsService instance = ProfileSettingsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> get _profileRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No signed-in CRESCO account was found.');
    }
    return _firestore.collection('cresco_profiles').doc(uid);
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile() {
    return _profileRef.snapshots();
  }

  Future<void> updateDisplayName(String displayName) async {
    final value = displayName.trim();
    if (value.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }
    if (value.length > 60) {
      throw ArgumentError('Display name is too long.');
    }

    await _profileRef.set(
      <String, dynamic>{
        'displayName': value,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<String> loadLanguageCode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString('cresco_language_code') ?? 'en';
  }

  Future<void> saveLanguageCode(String code) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('cresco_language_code', code);
  }

  Future<bool> loadBool(String key, {bool fallback = true}) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(key) ?? fallback;
  }

  Future<void> saveBool(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(key, value);
  }
}
