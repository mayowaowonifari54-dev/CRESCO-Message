import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../../themes/app_colors.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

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
    super.dispose();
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
                    const SizedBox(height: 8),

                    // ---------------------------------------------------------
                    // BRAND
                    // ---------------------------------------------------------

                    const CrescoBrand(
                      showMotto: false,
                    ),

                    const SizedBox(height: 24),

                    // ---------------------------------------------------------
                    // AUTH ARTWORK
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
                      child: const _AuthArtwork(),
                    ),

                    const SizedBox(height: 22),

                    // ---------------------------------------------------------
                    // HEADING
                    // ---------------------------------------------------------

                    const Text(
                      'Create your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Choose how you want to continue.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // ---------------------------------------------------------
                    // EMAIL
                    // ---------------------------------------------------------

                    _AuthMethodButton(
                      icon: Icons.email_outlined,
                      title: 'Continue with Email',
                      subtitle: 'Use a verification code',
                      onTap: () {
                        context.go('/auth/signup/email');
                      },
                    ),

                    const SizedBox(height: 12),

                    // ---------------------------------------------------------
                    // PHONE
                    // ---------------------------------------------------------

                    _AuthMethodButton(
                      icon: Icons.phone_outlined,
                      title: 'Continue with Phone',
                      subtitle: 'Use a one-time verification code',
                      onTap: () {
                        context.go('/auth/signup/phone');
                      },
                    ),

                    const SizedBox(height: 12),

                    // ---------------------------------------------------------
                    // GOOGLE
                    // ---------------------------------------------------------

                    _AuthMethodButton(
                      icon: Icons.g_mobiledata_rounded,
                      title: 'Continue with Google',
                      subtitle: 'Use your Google account',
                      onTap: () {
                        _showComingSoon(context);
                      },
                    ),

                    const SizedBox(height: 26),

                    // ---------------------------------------------------------
                    // DIVIDER
                    // ---------------------------------------------------------

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFFDCE4F2),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFFDCE4F2),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // ---------------------------------------------------------
                    // LOGIN
                    // ---------------------------------------------------------

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account?',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            context.go('/auth/login');
                          },
                          child: const Text(
                            'Log in',
                            style: TextStyle(
                              color: CrescoColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // ---------------------------------------------------------
                    // MOTTO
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

                    const SizedBox(height: 6),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Google sign-in will be connected shortly.',
        ),
      ),
    );
  }
}

// =============================================================================
// AUTH METHOD BUTTON
// =============================================================================

class _AuthMethodButton extends StatelessWidget {
  const _AuthMethodButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE1E8F5),
            ),
            boxShadow: [
              BoxShadow(
                color: CrescoColors.primary.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE1E8F5),
                  ),
                ),
                child: Icon(
                  icon,
                  color: CrescoColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF94A3B8),
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CODE-DRAWN AUTH ARTWORK
// =============================================================================

class _AuthArtwork extends StatelessWidget {
  const _AuthArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 185,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // -------------------------------------------------------------------
          // SOFT GLOW
          // -------------------------------------------------------------------

          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.13),
                  CrescoColors.secondary.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // -------------------------------------------------------------------
          // OUTER CONNECTION RING
          // -------------------------------------------------------------------

          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.primary.withValues(alpha: 0.11),
                width: 1.5,
              ),
            ),
          ),

          // -------------------------------------------------------------------
          // INNER CONNECTION RING
          // -------------------------------------------------------------------

          Container(
            width: 98,
            height: 98,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CrescoColors.secondary.withValues(alpha: 0.12),
                width: 1.5,
              ),
            ),
          ),

          // -------------------------------------------------------------------
          // CENTRAL MESSAGE CORE
          // -------------------------------------------------------------------

          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: CrescoColors.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.20),
                  blurRadius: 28,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.chat_bubble_rounded,
              color: Colors.white,
              size: 35,
            ),
          ),

          // -------------------------------------------------------------------
          // LEFT TRUST BUBBLE
          // -------------------------------------------------------------------

          const Positioned(
            left: 10,
            top: 58,
            child: _FloatingBubble(
              icon: Icons.check_rounded,
              iconColor: CrescoColors.success,
            ),
          ),

          // -------------------------------------------------------------------
          // RIGHT PRIVACY BUBBLE
          // -------------------------------------------------------------------

          const Positioned(
            right: 8,
            top: 42,
            child: _FloatingBubble(
              icon: Icons.lock_outline_rounded,
              iconColor: CrescoColors.primary,
            ),
          ),

          // -------------------------------------------------------------------
          // TRUST BADGE
          // -------------------------------------------------------------------

          Positioned(
            left: 48,
            bottom: 18,
            child: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE1E8F5),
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
                Icons.verified_user_rounded,
                color: CrescoColors.primary,
                size: 17,
              ),
            ),
          ),

          // -------------------------------------------------------------------
          // DECORATIVE DOTS
          // -------------------------------------------------------------------

          const Positioned(
            right: 44,
            bottom: 24,
            child: _Dot(size: 7),
          ),

          const Positioned(
            left: 34,
            top: 32,
            child: _Dot(size: 5),
          ),

          const Positioned(
            right: 28,
            top: 82,
            child: _Dot(size: 4),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// FLOATING BUBBLE
// =============================================================================

class _FloatingBubble extends StatelessWidget {
  const _FloatingBubble({
    required this.icon,
    required this.iconColor,
  });

  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE1E8F5),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: 21,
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