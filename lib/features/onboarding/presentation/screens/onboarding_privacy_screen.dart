import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class OnboardingPrivacyScreen extends StatefulWidget {
  const OnboardingPrivacyScreen({super.key});

  @override
  State<OnboardingPrivacyScreen> createState() =>
      _OnboardingPrivacyScreenState();
}

class _OnboardingPrivacyScreenState extends State<OnboardingPrivacyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF020B24),
              Color(0xFF071642),
              Color(0xFF10165A),
              Color(0xFF050B24),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              children: [
                const CrescoBrand(showMotto: false),

                const SizedBox(height: 12),

                const Align(
                  alignment: Alignment.centerRight,
                  child: _StepIndicator(
                    currentStep: 2,
                    totalSteps: 3,
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            final rotation =
                                _controller.value * math.pi * 2;

                            return Transform.rotate(
                              angle: rotation * 0.12,
                              child: child,
                            );
                          },
                          child: const _PrivacyArtwork(),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Privacy built into',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.7,
                        ),
                      ),

                      ShaderMask(
                        shaderCallback: (bounds) {
                          return CrescoColors.brandGradient.createShader(
                            Rect.fromLTWH(
                              0,
                              0,
                              bounds.width,
                              bounds.height,
                            ),
                          );
                        },
                        child: Text(
                          'every connection.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Your identity is yours. '
                        'Your conversations stay yours.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const _FeaturePill(
                        icon: Icons.fingerprint_rounded,
                        text: 'Share your CRESCO ID without exposing your number',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: CrescoColors.brandGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: CrescoColors.primary.withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 22,
                          offset: const Offset(0, 9),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        context.go('/onboarding/safety');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        totalSteps,
        (index) {
          final active = index + 1 == currentStep;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(left: 5),
            width: active ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFF60A5FA)
                  : Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 360,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color(0xFF60A5FA),
            size: 18,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyArtwork extends StatelessWidget {
  const _PrivacyArtwork();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PrivacyPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _PrivacyPainter extends CustomPainter {
  const _PrivacyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    // Main glow.
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2563EB).withValues(alpha: 0.28),
          const Color(0xFF7C3AED).withValues(alpha: 0.10),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 180,
        ),
      );

    canvas.drawCircle(
      center,
      180,
      glowPaint,
    );

    // Outer privacy rings.
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.25);

    canvas.drawCircle(
      center,
      142,
      outerRing,
    );

    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = const SweepGradient(
        colors: [
          Color(0xFF2563EB),
          Color(0xFF7C3AED),
          Color(0xFFF97316),
          Color(0xFF2563EB),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 112,
        ),
      );

    canvas.drawCircle(
      center,
      112,
      innerRing,
    );

    // Protected communication core.
    final corePaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF3B82F6),
          Color(0xFF1D4ED8),
          Color(0xFF312E81),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 76,
        ),
      );

    canvas.drawCircle(
      center,
      76,
      corePaint,
    );

    // Shield.
    final shieldPath = Path();

    shieldPath.moveTo(
      center.dx,
      center.dy - 47,
    );

    shieldPath.lineTo(
      center.dx + 39,
      center.dy - 31,
    );

    shieldPath.lineTo(
      center.dx + 33,
      center.dy + 13,
    );

    shieldPath.cubicTo(
      center.dx + 28,
      center.dy + 38,
      center.dx + 10,
      center.dy + 53,
      center.dx,
      center.dy + 58,
    );

    shieldPath.cubicTo(
      center.dx - 10,
      center.dy + 53,
      center.dx - 28,
      center.dy + 38,
      center.dx - 33,
      center.dy + 13,
    );

    shieldPath.lineTo(
      center.dx - 39,
      center.dy - 31,
    );

    shieldPath.close();

    final shieldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF93C5FD),
          Color(0xFF60A5FA),
          Color(0xFF2563EB),
        ],
      ).createShader(
        Rect.fromCenter(
          center: center,
          width: 90,
          height: 120,
        ),
      );

    canvas.drawPath(
      shieldPath,
      shieldPaint,
    );

    // Shield inner area.
    final innerShield = Path();

    innerShield.moveTo(
      center.dx,
      center.dy - 34,
    );

    innerShield.lineTo(
      center.dx + 27,
      center.dy - 23,
    );

    innerShield.lineTo(
      center.dx + 23,
      center.dy + 9,
    );

    innerShield.cubicTo(
      center.dx + 19,
      center.dy + 28,
      center.dx + 7,
      center.dy + 39,
      center.dx,
      center.dy + 44,
    );

    innerShield.cubicTo(
      center.dx - 7,
      center.dy + 39,
      center.dx - 19,
      center.dy + 28,
      center.dx - 23,
      center.dy + 9,
    );

    innerShield.lineTo(
      center.dx - 27,
      center.dy - 23,
    );

    innerShield.close();

    final innerPaint = Paint()
      ..color = const Color(0xFF1E40AF).withValues(alpha: 0.75);

    canvas.drawPath(
      innerShield,
      innerPaint,
    );

    // Lock body.
    final lockPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95);

    final lockBody = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center.translate(0, 11),
        width: 37,
        height: 29,
      ),
      const Radius.circular(7),
    );

    canvas.drawRRect(
      lockBody,
      lockPaint,
    );

    // Lock shackle.
    final shacklePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.95);

    final shackle = Path()
      ..moveTo(
        center.dx - 12,
        center.dy + 2,
      )
      ..lineTo(
        center.dx - 12,
        center.dy - 7,
      )
      ..quadraticBezierTo(
        center.dx - 12,
        center.dy - 22,
        center.dx,
        center.dy - 22,
      )
      ..quadraticBezierTo(
        center.dx + 12,
        center.dy - 22,
        center.dx + 12,
        center.dy - 7,
      )
      ..lineTo(
        center.dx + 12,
        center.dy + 2,
      );

    canvas.drawPath(
      shackle,
      shacklePaint,
    );

    // Lock keyhole.
    final keyholePaint = Paint()
      ..color = const Color(0xFF2563EB);

    canvas.drawCircle(
      center.translate(0, 10),
      4,
      keyholePaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, 16),
          width: 4,
          height: 9,
        ),
        const Radius.circular(2),
      ),
      keyholePaint,
    );

    // CRESCO ID card.
    final idCenter = center.translate(-112, -70);

    final idShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.15);

    final idRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: idCenter,
        width: 82,
        height: 49,
      ),
      const Radius.circular(12),
    );

    canvas.drawRRect(
      idRect,
      idShadow,
    );

    final idPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF7C3AED),
          Color(0xFF2563EB),
        ],
      ).createShader(idRect.outerRect);

    canvas.drawRRect(
      idRect,
      idPaint,
    );

    final idTextPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95);

    canvas.drawCircle(
      idCenter.translate(-22, -2),
      8,
      idTextPaint,
    );

    final idLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      idCenter.translate(-7, -7),
      idCenter.translate(24, -7),
      idLinePaint,
    );

    canvas.drawLine(
      idCenter.translate(-7, 3),
      idCenter.translate(17, 3),
      idLinePaint,
    );

    canvas.drawLine(
      idCenter.translate(-7, 13),
      idCenter.translate(8, 13),
      idLinePaint,
    );

    // Protected message bubble.
    final messageCenter = center.translate(111, 67);

    final messagePaint = Paint()
      ..color = const Color(0xFFF97316);

    final messageRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: messageCenter,
        width: 78,
        height: 48,
      ),
      const Radius.circular(14),
    );

    canvas.drawRRect(
      messageRect,
      messagePaint,
    );

    final messageTail = Path()
      ..moveTo(
        messageCenter.dx + 12,
        messageCenter.dy + 23,
      )
      ..lineTo(
        messageCenter.dx + 25,
        messageCenter.dy + 36,
      )
      ..lineTo(
        messageCenter.dx + 28,
        messageCenter.dy + 21,
      )
      ..close();

    canvas.drawPath(
      messageTail,
      messagePaint,
    );

    final messageDotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9);

    for (var i = -1; i <= 1; i++) {
      canvas.drawCircle(
        messageCenter.translate(i * 8.5, 0),
        3,
        messageDotPaint,
      );
    }

    // Tiny privacy stars.
    final starPaint = Paint()
      ..color = const Color(0xFF93C5FD).withValues(alpha: 0.7);

    final stars = [
      center.translate(-130, 48),
      center.translate(130, -52),
      center.translate(82, -105),
      center.translate(-70, 115),
    ];

    for (final star in stars) {
      canvas.drawCircle(
        star,
        3,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}