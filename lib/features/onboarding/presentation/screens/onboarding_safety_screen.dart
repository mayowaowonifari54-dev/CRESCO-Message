import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class OnboardingSafetyScreen extends StatefulWidget {
  const OnboardingSafetyScreen({super.key});

  @override
  State<OnboardingSafetyScreen> createState() =>
      _OnboardingSafetyScreenState();
}

class _OnboardingSafetyScreenState extends State<OnboardingSafetyScreen>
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
                    currentStep: 3,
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
                          child: const _SafetyArtwork(),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Safety that works',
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
                          'with you.',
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
                        'CRESCO helps you recognize risk before it becomes a problem.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const _FeaturePill(
                        icon: Icons.shield_rounded,
                        text:
                            'Age-aware controls, reporting, blocking and Trust Intelligence work together',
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
                        context.go('/auth');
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

class _SafetyArtwork extends StatelessWidget {
  const _SafetyArtwork();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SafetyPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _SafetyPainter extends CustomPainter {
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

    // Outer safety ring.
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.25);

    canvas.drawCircle(
      center,
      142,
      outerRing,
    );

    // Inner rotating ring.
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

    // Protected core.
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

    // Keyhole.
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

    // Trusted indicator.
    _drawBadge(
      canvas,
      center.translate(-112, -70),
      const Color(0xFF34D399),
      Icons.verified_rounded,
    );

    // Warning indicator.
    _drawBadge(
      canvas,
      center.translate(112, -5),
      const Color(0xFFFBBF24),
      Icons.priority_high_rounded,
    );

    // Restricted indicator.
    _drawBadge(
      canvas,
      center.translate(-94, 79),
      const Color(0xFFF87171),
      Icons.block_rounded,
    );

    // Floating dots.
    final dotPaint = Paint();

    final dots = [
      center.translate(-124, 35),
      center.translate(126, -54),
      center.translate(73, 84),
      center.translate(-69, -91),
    ];

    for (final dot in dots) {
      dotPaint.color = Colors.white.withValues(alpha: 0.35);

      canvas.drawCircle(
        dot,
        3,
        dotPaint,
      );
    }
  }

  void _drawBadge(
    Canvas canvas,
    Offset position,
    Color color,
    IconData icon,
  ) {
    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        10,
      );

    canvas.drawCircle(
      position,
      21,
      shadowPaint,
    );

    final backgroundPaint = Paint()
      ..color = const Color(0xFF121B35);

    canvas.drawCircle(
      position,
      18,
      backgroundPaint,
    );

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color.withValues(alpha: 0.75);

    canvas.drawCircle(
      position,
      18,
      borderPaint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(
          icon.codePoint,
        ),
        style: TextStyle(
          fontSize: 17,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      position -
          Offset(
            textPainter.width / 2,
            textPainter.height / 2,
          ),
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}