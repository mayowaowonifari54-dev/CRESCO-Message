import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _pendingEmailKey = 'pending_email_sign_in';

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> sendEmailSignInLink({
    required String email,
  }) async {
    final normalizedEmail = email.trim();

    if (normalizedEmail.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-email',
        message: 'Please enter a valid email address.',
      );
    }

    final actionCodeSettings = ActionCodeSettings(
      url: _emailVerificationReturnUrl(normalizedEmail),
      handleCodeInApp: true,
    );

    await _auth.sendSignInLinkToEmail(
      email: normalizedEmail,
      actionCodeSettings: actionCodeSettings,
    );

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _pendingEmailKey,
      normalizedEmail,
    );
  }

  String _emailVerificationReturnUrl(String email) {
    if (kIsWeb) {
      final currentUri = Uri.base;

      final returnUri = currentUri.replace(
        path: '/auth/signup/email/verification',
        queryParameters: <String, String>{
          'email': email,
        },
        fragment: '',
      );

      return returnUri.toString();
    }

    return Uri(
      scheme: 'https',
      host: 'cresco-message.firebaseapp.com',
      path: '/finishSignIn',
      queryParameters: <String, String>{
        'email': email,
      },
    ).toString();
  }

  Future<String?> getPendingEmail() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString(_pendingEmailKey);
  }

  Future<void> clearPendingEmail() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_pendingEmailKey);
  }

  bool isEmailSignInLink(String link) {
    return _auth.isSignInWithEmailLink(link);
  }

  Future<UserCredential> signInWithEmailLink({
    required String email,
    required String emailLink,
  }) async {
    final credential = await _auth.signInWithEmailLink(
      email: email.trim(),
      emailLink: emailLink,
    );

    await clearPendingEmail();

    return credential;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}