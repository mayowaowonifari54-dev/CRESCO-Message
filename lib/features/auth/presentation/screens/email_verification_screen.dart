import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends State<EmailVerificationScreen> {
  final AuthService _authService = AuthService.instance;

  bool _isCheckingLink = false;
  bool _isVerified = false;
  bool _isLoadingEmail = true;

  String? _pendingEmail;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _initializeVerification();
  }

  Future<void> _initializeVerification() async {
    try {
      final email = await _authService.getPendingEmail();

      if (!mounted) return;

      setState(() {
        _pendingEmail = email;
        _isLoadingEmail = false;
      });

      await _checkForEmailLink();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingEmail = false;
        _errorMessage =
            'We could not load your verification information. Please try again.';
      });
    }
  }

  Future<void> _checkForEmailLink() async {
    /*
     * Firebase sends the user back to this page with query parameters
     * such as:
     *
     * ?apiKey=...
     * &oobCode=...
     * &mode=signIn
     *
     * CRESCO also includes the email address in the callback URL so
     * Firebase can complete passwordless email-link authentication.
     */
    final browserUri = Uri.base;

    final firebaseEmailLink = browserUri
        .replace(
          fragment: '',
        )
        .toString();

    debugPrint(
      'CRESCO Firebase email verification URL: $firebaseEmailLink',
    );

    final isFirebaseEmailLink =
        _authService.isEmailSignInLink(firebaseEmailLink);

    debugPrint(
      'CRESCO Firebase email link detected: $isFirebaseEmailLink',
    );

    if (!isFirebaseEmailLink) {
      return;
    }

    if (!mounted) return;

    setState(() {
      _isCheckingLink = true;
      _errorMessage = null;
    });

    try {
      /*
       * First try to retrieve the email directly from the Firebase
       * callback URL.
       *
       * If it is not present, fall back to the locally stored email.
       */
      String? email = browserUri.queryParameters['email'];

      if (email == null || email.trim().isEmpty) {
        email = _pendingEmail;
      }

      if (email == null || email.trim().isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-email',
          message:
              'We need your email address to complete verification.',
        );
      }

      email = email.trim();

      debugPrint(
        'CRESCO Firebase sign-in starting for: $email',
      );

      final credential = await _authService.signInWithEmailLink(
        email: email,
        emailLink: firebaseEmailLink,
      );

      debugPrint(
        'CRESCO Firebase sign-in successful.',
      );

      debugPrint(
        'CRESCO Firebase UID: ${credential.user?.uid}',
      );

      if (!mounted) return;

      setState(() {
        _isVerified = true;
        _isCheckingLink = false;
      });

      await Future<void>.delayed(
        const Duration(milliseconds: 900),
      );

      if (!mounted) return;

      /*
       * Firebase authentication is complete here.
       *
       * Account Setup is the next stage. It will use
       * FirebaseAuth.instance.currentUser to create the
       * CRESCO profile and CRESCO ID.
       */
      context.go('/auth/account-setup');
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'CRESCO Firebase verification failed: ${error.code}',
      );

      debugPrint(
        'CRESCO Firebase error: ${error.message}',
      );

      if (!mounted) return;

      setState(() {
        _isCheckingLink = false;
        _errorMessage = _friendlyFirebaseError(error);
      });
    } catch (error) {
      debugPrint(
        'CRESCO unexpected verification error: $error',
      );

      if (!mounted) return;

      setState(() {
        _isCheckingLink = false;
        _errorMessage =
            'We could not complete your email verification. Please try again.';
      });
    }
  }

  String _friendlyFirebaseError(
    FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'invalid-action-code':
        return 'This verification link is invalid or has already been used.';

      case 'expired-action-code':
        return 'This verification link has expired. Please request a new one.';

      case 'invalid-email':
        return 'The email address is not valid.';

      case 'missing-email':
        return 'Your email address is required to complete verification.';

      case 'user-disabled':
        return 'This account has been disabled.';

      case 'invalid-credential':
        return 'This verification link could not be accepted. Please request a new link.';

      case 'network-request-failed':
        return 'A network error occurred. Please check your connection and try again.';

      case 'operation-not-allowed':
        return 'Email link sign-in is not enabled in Firebase Authentication.';

      default:
        return error.message ??
            'We could not complete your email verification.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EEFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 460,
              ),
              child: Column(
                children: [
                  const CrescoBrand(
                    showMotto: false,
                  ),

                  const SizedBox(height: 42),

                  _VerificationArtwork(
                    checking: _isCheckingLink,
                    verified: _isVerified,
                  ),

                  const SizedBox(height: 34),

                  if (_isLoadingEmail)
                    _buildLoadingState()
                  else if (_isCheckingLink)
                    _buildCheckingState()
                  else if (_isVerified)
                    _buildVerifiedState()
                  else
                    _buildWaitingState(),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    _buildErrorCard(),
                  ],

                  const SizedBox(height: 32),

                  if (!_isCheckingLink &&
                      !_isVerified &&
                      !_isLoadingEmail)
                    _buildBackButton(),

                  const SizedBox(height: 28),

                  Text(
                    'Private. Trusted. Connected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: CrescoColors.lightTextSecondary
                          .withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Column(
      children: [
        Text(
          'Preparing verification',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Please wait while CRESCO prepares your secure verification.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextSecondary,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        SizedBox(height: 24),
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckingState() {
    return const Column(
      children: [
        Text(
          'Verifying your email',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Please wait while CRESCO securely completes your sign-in.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextSecondary,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        SizedBox(height: 24),
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedState() {
    return const Column(
      children: [
        Text(
          'Email verified',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Your email has been verified successfully.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextSecondary,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingState() {
    return Column(
      children: [
        const Text(
          'Check your email',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'We sent you a secure sign-in link. Open it to verify your email and continue.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: CrescoColors.lightTextSecondary,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        if (_pendingEmail != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: CrescoColors.lightBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 19,
                  color: CrescoColors.primary,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    _pendingEmail!,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CrescoColors.lightTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CrescoColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: CrescoColors.error.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: CrescoColors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: CrescoColors.lightTextPrimary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return TextButton.icon(
      onPressed: () => context.go('/auth/signup/email'),
      icon: const Icon(Icons.arrow_back_rounded),
      label: const Text('Back to email'),
      style: TextButton.styleFrom(
        foregroundColor: CrescoColors.primary,
      ),
    );
  }
}

class _VerificationArtwork extends StatelessWidget {
  const _VerificationArtwork({
    required this.checking,
    required this.verified,
  });

  final bool checking;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final Color iconColor =
        verified ? CrescoColors.success : CrescoColors.primary;

    final IconData icon = verified
        ? Icons.mark_email_read_rounded
        : Icons.mark_email_unread_rounded;

    return SizedBox(
      width: 180,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CrescoColors.primary.withValues(alpha: 0.06),
            ),
          ),
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: CrescoColors.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.22),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 48,
            ),
          ),
          Positioned(
            top: 10,
            right: 18,
            child: _SmallBadge(
              icon: Icons.verified_rounded,
              color: iconColor,
            ),
          ),
          Positioned(
            bottom: 18,
            left: 10,
            child: _SmallBadge(
              icon: Icons.lock_rounded,
              color: CrescoColors.secondary,
            ),
          ),
          if (checking)
            const Positioned(
              bottom: 0,
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: color,
        size: 19,
      ),
    );
  }
}