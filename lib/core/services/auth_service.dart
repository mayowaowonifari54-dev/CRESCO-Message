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

  // ===========================================================================
  // EMAIL LINK AUTHENTICATION
  // ===========================================================================

  Future<void> sendEmailSignInLink({
    required String email,
  }) async {
    final normalizedEmail = email.trim();

    /*
     * During local Flutter Web development, the verification route lives
     * inside the Flutter application itself.
     *
     * We use the current browser origin so the verification link returns
     * to the same CRESCO application regardless of the development port.
     */
    final actionCodeSettings = ActionCodeSettings(
      url: _emailVerificationReturnUrl(),
      handleCodeInApp: true,
    );

    await _auth.sendSignInLinkToEmail(
      email: normalizedEmail,
      actionCodeSettings: actionCodeSettings,
    );

    /*
     * Store the email locally.
     *
     * Firebase requires the email address to be supplied again when
     * completing an email-link sign-in. We deliberately do not put the
     * email address into the URL.
     */
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _pendingEmailKey,
      normalizedEmail,
    );
  }

  String _emailVerificationReturnUrl() {
    if (kIsWeb) {
      final currentUri = Uri.base;

      return currentUri
          .replace(
            path: '/auth/signup/email/verification',
            query: '',
            fragment: '',
          )
          .toString();
    }

    /*
     * Mobile configuration will be handled separately when the native
     * email-link authentication flow is implemented.
     */
    return 'https://cresco-message.firebaseapp.com/finishSignIn';
  }

  // ===========================================================================
  // PENDING EMAIL
  // ===========================================================================

  Future<String?> getPendingEmail() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString(_pendingEmailKey);
  }

  Future<void> clearPendingEmail() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_pendingEmailKey);
  }

  // ===========================================================================
  // EMAIL LINK DETECTION
  // ===========================================================================

  bool isEmailSignInLink(String link) {
    return _auth.isSignInWithEmailLink(link);
  }

  // ===========================================================================
  // COMPLETE EMAIL LINK SIGN-IN
  // ===========================================================================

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

  // ===========================================================================
  // SIGN OUT
  // ===========================================================================

  Future<void> signOut() async {
    await _auth.signOut();
  }
}