import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/cresco_brand.dart';
import '../../../../../themes/app_colors.dart';

class EmailSignupScreen extends StatefulWidget {
  const EmailSignupScreen({super.key});

  @override
  State<EmailSignupScreen> createState() => _EmailSignupScreenState();
}

class _EmailSignupScreenState extends State<EmailSignupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final TextEditingController _emailController = TextEditingController();

  final AuthService _authService = AuthService.instance;

  bool _isSendingLink = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // ===========================================================================
  // SEND EMAIL VERIFICATION LINK
  // ===========================================================================

  Future<void> _continue() async {
    if (_isSendingLink) return;

    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Please enter your email address.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Please enter a valid email address.');
      return;
    }

    setState(() {
      _isSendingLink = true;
    });

    try {
      await _authService.sendEmailSignInLink(
        email: email,
      );

      if (!mounted) return;

      setState(() {
        _isSendingLink = false;
      });

      context.go('/auth/signup/email/verification');
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _isSendingLink = false;
      });

      _showMessage(
        _friendlyFirebaseError(error),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSendingLink = false;
      });

      _showMessage(
        'We could not send the verification email. Please try again.',
      );
    }
  }

  // ===========================================================================
  // FIREBASE ERROR MESSAGES
  // ===========================================================================

  String _friendlyFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'operation-not-allowed':
        return 'Email Link sign-in is not enabled in Firebase yet.';

      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';

      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';

      default:
        return error.message ??
            'We could not send the verification email. Please try again.';
    }
  }

  // ===========================================================================
  // SNACKBAR
  // ===========================================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 207, 220, 248),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: Column(
                  children: [
                    // ---------------------------------------------------------
                    // TOP BAR
                    // ---------------------------------------------------------

                    Row(
                      children: [
                        _BackButton(
                          onTap: () => context.pop(),
                        ),
                        const Spacer(),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // ---------------------------------------------------------
                    // BRAND
                    // ---------------------------------------------------------

                    const CrescoBrand(
                      showMotto: false,
                    ),

                    const SizedBox(height: 28),

                    // ---------------------------------------------------------
                    // ARTWORK
                    // ---------------------------------------------------------

                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final movement =
                            math.sin(_controller.value * math.pi * 2) * 4;

                        return Transform.translate(
                          offset: Offset(0, movement),
                          child: child,
                        );
                      },
                      child: const _EmailArtwork(),
                    ),

                    const SizedBox(height: 20),

                    // ---------------------------------------------------------
                    // HEADING
                    // ---------------------------------------------------------

                    const Text(
                      'Continue with Email',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Enter your email and we’ll use it to verify your account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // ---------------------------------------------------------
                    // EMAIL FIELD
                    // ---------------------------------------------------------

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Email address',
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      enabled: !_isSendingLink,
                      onSubmitted: (_) => _continue(),
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: 'you@example.com',
                        hintStyle: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: CrescoColors.primary,
                          size: 21,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCE4F2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCE4F2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: CrescoColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ---------------------------------------------------------
                    // VERIFICATION NOTE
                    // ---------------------------------------------------------

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFDCE4F2),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: CrescoColors.primary,
                            size: 19,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'No password needed. CRESCO will send you a secure verification link.',
                              style: TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 12,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ---------------------------------------------------------
                    // CONTINUE BUTTON
                    // ---------------------------------------------------------

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isSendingLink ? null : _continue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CrescoColors.primary,
                          disabledBackgroundColor:
                              CrescoColors.primary.withValues(alpha: 0.65),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: _isSendingLink
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 9),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 19,
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ---------------------------------------------------------
                    // FOOTER
                    // ---------------------------------------------------------

                    const Text(
                      'Private. Trusted. Connected.',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.7,
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// =============================================================================
// BACK BUTTON
// =============================================================================

class _BackButton extends StatelessWidget {
  const _BackButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFDCE4F2),
            ),
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF334155),
            size: 21,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// EMAIL ARTWORK
// =============================================================================

class _EmailArtwork extends StatelessWidget {
  const _EmailArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 235,
      height: 175,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft glow
          Container(
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.14),
                  CrescoColors.secondary.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Outer ring
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.primary.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
          ),

          // Inner ring
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.secondary.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
          ),

          // Central email card
          Container(
            width: 92,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFDCE4F2),
              ),
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.12),
                  blurRadius: 25,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 56,
                height: 42,
                decoration: BoxDecoration(
                  gradient: CrescoColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.email_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),

          // Verification badge
          Positioned(
            right: 27,
            top: 30,
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFDCE4F2),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: CrescoColors.success,
                size: 19,
              ),
            ),
          ),

          // Privacy badge
          Positioned(
            left: 27,
            bottom: 28,
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFDCE4F2),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                color: CrescoColors.primary,
                size: 18,
              ),
            ),
          ),

          // Decorative dots
          const Positioned(
            left: 36,
            top: 31,
            child: _Dot(size: 5),
          ),

          const Positioned(
            right: 29,
            bottom: 28,
            child: _Dot(size: 6),
          ),

          const Positioned(
            right: 12,
            top: 83,
            child: _Dot(size: 4),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// DECORATIVE DOT
// =============================================================================

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: CrescoColors.primary,
      ),
    );
  }
}