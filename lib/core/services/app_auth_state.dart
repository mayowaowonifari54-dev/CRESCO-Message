import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Represents the current authentication and CRESCO profile state.
enum AppAuthStatus {
  /// Firebase is still restoring/checking the authentication session.
  loading,

  /// No Firebase user is currently signed in.
  signedOut,

  /// A Firebase user exists, but their CRESCO profile is not complete.
  profileIncomplete,

  /// A Firebase user exists and their CRESCO profile is complete.
  profileComplete,
}

/// Central authentication/profile state used by the application router.
///
/// This class does not create profiles or modify profile data.
/// It only observes Firebase Authentication and the existing
/// `cresco_profiles/{uid}` document.
class AppAuthState extends ChangeNotifier {
  AppAuthState._() {
    _startListening();
  }

  static final AppAuthState instance = AppAuthState._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<User?>? _authSubscription;

  AppAuthStatus _status = AppAuthStatus.loading;

  AppAuthStatus get status => _status;

  bool get isLoading => _status == AppAuthStatus.loading;

  bool get isSignedOut => _status == AppAuthStatus.signedOut;

  bool get isProfileIncomplete =>
      _status == AppAuthStatus.profileIncomplete;

  bool get isProfileComplete => _status == AppAuthStatus.profileComplete;

  User? get currentUser => _auth.currentUser;

  Future<void> _startListening() async {
    _authSubscription = _auth.authStateChanges().listen(
      (User? user) async {
        await _handleAuthStateChanged(user);
      },
    );

    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      _setStatus(AppAuthStatus.signedOut);
    }
  }

  Future<void> _handleAuthStateChanged(User? user) async {
    if (user == null) {
      _setStatus(AppAuthStatus.signedOut);
      return;
    }

    _setStatus(AppAuthStatus.loading);

    try {
      final profileSnapshot = await _firestore
          .collection('cresco_profiles')
          .doc(user.uid)
          .get();

      if (!profileSnapshot.exists) {
        _setStatus(AppAuthStatus.profileIncomplete);
        return;
      }

      final data = profileSnapshot.data();

      final profileComplete = data?['profileComplete'] == true;

      if (profileComplete) {
        _setStatus(AppAuthStatus.profileComplete);
      } else {
        _setStatus(AppAuthStatus.profileIncomplete);
      }
    } catch (error, stackTrace) {
      debugPrint(
        'AppAuthState: Failed to load CRESCO profile: $error',
      );
      debugPrintStack(stackTrace: stackTrace);

      // If authentication succeeded but the profile could not be
      // confirmed, keep the app from incorrectly treating the user
      // as signed out.
      _setStatus(AppAuthStatus.profileIncomplete);
    }
  }

  void _setStatus(AppAuthStatus newStatus) {
    if (_status == newStatus) {
      return;
    }

    _status = newStatus;
    notifyListeners();
  }

  /// Forces the current Firebase/profile state to be checked again.
  ///
  /// This is useful after Account Setup creates the CRESCO profile.
  Future<void> refresh() async {
    final user = _auth.currentUser;
    await _handleAuthStateChanged(user);
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }
}