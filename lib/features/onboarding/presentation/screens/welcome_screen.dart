import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // CRESCO Message branding.
                        const CrescoBrand(
                          showMotto: false,
                        ),

                        const SizedBox(height: 28),

                        // Human head + communication artwork.
                        SizedBox(
                          height: 360,
                          width: double.infinity,
                          child: AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              final movement =
                                  math.sin(
                                        _animationController.value *
                                            math.pi,
                                      ) *
                                      5;

                              return Transform.translate(
                                offset: Offset(0, -movement),
                                child: child,
                              );
                            },
                            child: const _HumanMessageArtwork(),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Welcome to',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 2),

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
                            'CRESCO Message',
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
                          'Connect with people you trust.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const SizedBox(height: 7),

                        // Official CRESCO Message motto.
                        Text(
                          'Private. Trusted. Connected.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF8FB7FF),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Get Started button.
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: CrescoColors.brandGradient,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: CrescoColors.primary.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                context.go('/onboarding/intro');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 23,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HumanMessageArtwork extends StatelessWidget {
  const _HumanMessageArtwork();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HumanMessagePainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _HumanMessagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Soft glow behind the head.
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2563EB).withValues(alpha: 0.25),
          const Color(0xFF7C3AED).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center.translate(0, -5),
          radius: 175,
        ),
      );

    canvas.drawCircle(
      center.translate(0, -5),
      175,
      glowPaint,
    );

    // Human head silhouette.
    final headPath = Path();

    headPath.moveTo(
      center.dx - 82,
      center.dy + 125,
    );

    headPath.cubicTo(
      center.dx - 94,
      center.dy + 70,
      center.dx - 91,
      center.dy + 25,
      center.dx - 78,
      center.dy - 35,
    );

    headPath.cubicTo(
      center.dx - 68,
      center.dy - 83,
      center.dx - 38,
      center.dy - 118,
      center.dx + 8,
      center.dy - 125,
    );

    headPath.cubicTo(
      center.dx + 52,
      center.dy - 132,
      center.dx + 82,
      center.dy - 104,
      center.dx + 90,
      center.dy - 63,
    );

    headPath.cubicTo(
      center.dx + 94,
      center.dy - 42,
      center.dx + 89,
      center.dy - 18,
      center.dx + 97,
      center.dy - 3,
    );

    headPath.cubicTo(
      center.dx + 105,
      center.dy + 6,
      center.dx + 119,
      center.dy + 12,
      center.dx + 119,
      center.dy + 19,
    );

    headPath.cubicTo(
      center.dx + 119,
      center.dy + 27,
      center.dx + 105,
      center.dy + 29,
      center.dx + 103,
      center.dy + 37,
    );

    headPath.cubicTo(
      center.dx + 111,
      center.dy + 42,
      center.dx + 109,
      center.dy + 48,
      center.dx + 100,
      center.dy + 50,
    );

    headPath.cubicTo(
      center.dx + 104,
      center.dy + 72,
      center.dx + 91,
      center.dy + 89,
      center.dx + 69,
      center.dy + 96,
    );

    headPath.cubicTo(
      center.dx + 55,
      center.dy + 101,
      center.dx + 51,
      center.dy + 115,
      center.dx + 50,
      center.dy + 132,
    );

    headPath.lineTo(
      center.dx - 82,
      center.dy + 125,
    );

    headPath.close();

    final headPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF075BFF),
          Color(0xFF2932E8),
          Color(0xFF7C3AED),
          Color(0xFFFB7185),
        ],
        stops: [
          0.0,
          0.48,
          0.78,
          1.0,
        ],
      ).createShader(
        Rect.fromLTWH(
          center.dx - 120,
          center.dy - 140,
          250,
          300,
        ),
      );

    canvas.drawPath(
      headPath,
      headPaint,
    );

    // Head outline.
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.55);

    canvas.drawPath(
      headPath,
      outlinePaint,
    );

    // Communication orbit.
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF2563EB),
          Color(0xFF7C3AED),
          Color(0xFFF97316),
        ],
      ).createShader(
        Rect.fromLTWH(
          center.dx - 145,
          center.dy - 85,
          290,
          170,
        ),
      );

    final orbitRect = Rect.fromCenter(
      center: center.translate(-2, -5),
      width: 285,
      height: 145,
    );

    canvas.drawOval(
      orbitRect,
      orbitPaint,
    );

    // Second communication orbit.
    final orbit2Paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF4F46E5).withValues(alpha: 0.65);

    final orbit2 = Rect.fromCenter(
      center: center.translate(-5, 38),
      width: 270,
      height: 115,
    );

    canvas.drawOval(
      orbit2,
      orbit2Paint,
    );

    // Message bubbles.
    _drawMessageBubble(
      canvas,
      center.translate(-68, -55),
      width: 105,
      height: 65,
      color: const Color(0xFF2563EB),
      tailDirection: TailDirection.bottomLeft,
    );

    _drawDots(
      canvas,
      center.translate(-68, -55),
      spacing: 13,
    );

    _drawMessageBubble(
      canvas,
      center.translate(-103, 28),
      width: 82,
      height: 53,
      color: const Color(0xFF7C3AED),
      tailDirection: TailDirection.bottomRight,
    );

    _drawDots(
      canvas,
      center.translate(-103, 28),
      spacing: 11,
      count: 3,
    );

    _drawMessageBubble(
      canvas,
      center.translate(22, 72),
      width: 102,
      height: 62,
      color: const Color(0xFFF97316),
      tailDirection: TailDirection.bottomRight,
    );

    _drawDots(
      canvas,
      center.translate(22, 72),
      spacing: 13,
    );
  }

  void _drawMessageBubble(
    Canvas canvas,
    Offset center, {
    required double width,
    required double height,
    required Color color,
    required TailDirection tailDirection,
  }) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: width,
        height: height,
      ),
      const Radius.circular(18),
    );

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.65),
        ],
      ).createShader(rect.outerRect);

    canvas.drawRRect(
      rect,
      paint,
    );

    final tail = Path();

    if (tailDirection == TailDirection.bottomLeft) {
      tail.moveTo(
        center.dx - width * 0.18,
        center.dy + height / 2 - 2,
      );
      tail.lineTo(
        center.dx - width * 0.34,
        center.dy + height / 2 + 20,
      );
      tail.lineTo(
        center.dx - width * 0.02,
        center.dy + height / 2 - 2,
      );
    } else {
      tail.moveTo(
        center.dx + width * 0.18,
        center.dy + height / 2 - 2,
      );
      tail.lineTo(
        center.dx + width * 0.34,
        center.dy + height / 2 + 20,
      );
      tail.lineTo(
        center.dx + width * 0.02,
        center.dy + height / 2 - 2,
      );
    }

    tail.close();

    canvas.drawPath(
      tail,
      paint,
    );

    // Bubble highlight.
    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(
      rect,
      highlight,
    );
  }

  void _drawDots(
    Canvas canvas,
    Offset center, {
    required double spacing,
    int count = 3,
  }) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85);

    final startX = center.dx - ((count - 1) * spacing / 2);

    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(
          startX + i * spacing,
          center.dy,
        ),
        4.5,
        paint,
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

enum TailDirection {
  bottomLeft,
  bottomRight,
}