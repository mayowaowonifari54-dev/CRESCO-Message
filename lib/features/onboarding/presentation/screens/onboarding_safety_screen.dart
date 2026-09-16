import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';

class OnboardingSafetyScreen extends StatelessWidget {
  const OnboardingSafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: CrescoColors.brandGradient,
                    ),
                    child: const Center(
                      child: Text(
                        'C',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'CRESCO Message',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              const _SafetyIllustration(),

              const SizedBox(height: 42),

              Text(
                'Safety that works with you.',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'CRESCO helps you understand who you connect with, '
                'while giving you tools to block, report, and manage '
                'unwanted communication.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.55,
                ),
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 8,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 30,
                    height: 5,
                    decoration: BoxDecoration(
                      color: CrescoColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    context.go('/auth');
                  },
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyIllustration extends StatefulWidget {
  const _SafetyIllustration();

  @override
  State<_SafetyIllustration> createState() => _SafetyIllustrationState();
}

class _SafetyIllustrationState extends State<_SafetyIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 190,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  primary.withValues(alpha: 0.08),
                  CrescoColors.secondary.withValues(alpha: 0.14),
                ],
              ),
            ),
          ),

          RotationTransition(
            turns: _rotationController,
            child: CustomPaint(
              size: const Size(170, 170),
              painter: _BlueOrbitPainter(
                primaryColor: primary,
              ),
            ),
          ),

          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: CrescoColors.brandGradient,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: primary.withValues(alpha: 0.24),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),

          // Only the shield itself is green.
          CustomPaint(
            size: const Size(82, 82),
            painter: _ShieldPainter(),
          ),

          const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 34,
          ),
        ],
      ),
    );
  }
}

class _BlueOrbitPainter extends CustomPainter {
  const _BlueOrbitPainter({
    required this.primaryColor,
  });

  final Color primaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.39;

    final orbitPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.15,
      math.pi * 0.75,
      false,
      orbitPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.95,
      math.pi * 0.38,
      false,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BlueOrbitPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor;
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF4ADE80),
          Color(0xFF16A34A),
          Color(0xFF15803D),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      )
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width * 0.5, size.height * 0.08)
      ..lineTo(size.width * 0.82, size.height * 0.20)
      ..lineTo(size.width * 0.78, size.height * 0.55)
      ..cubicTo(
        size.width * 0.74,
        size.height * 0.76,
        size.width * 0.61,
        size.height * 0.88,
        size.width * 0.5,
        size.height * 0.94,
      )
      ..cubicTo(
        size.width * 0.39,
        size.height * 0.88,
        size.width * 0.26,
        size.height * 0.76,
        size.width * 0.22,
        size.height * 0.55,
      )
      ..lineTo(size.width * 0.18, size.height * 0.20)
      ..close();

    canvas.drawShadow(
      path,
      const Color(0xFF16A34A),
      10,
      true,
    );

    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}