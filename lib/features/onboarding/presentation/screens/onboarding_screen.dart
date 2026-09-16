import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        context.go('/onboarding/intro');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              CustomPaint(
                painter: _SharpMountainPainter(
                  progress: _controller.value,
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        'CRESCO Message',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),

                      const Spacer(),

                      const Column(
                        children: <Widget>[
                          Text(
                            'Connect with confidence.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Private. Trusted. Connected.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      _SplashProgressBar(
                        progress: _controller.value,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Starting CRESCO Message',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SplashProgressBar extends StatelessWidget {
  const _SplashProgressBar({
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress,
          child: Container(
            decoration: BoxDecoration(
              gradient: CrescoColors.brandGradient,
              borderRadius: BorderRadius.circular(100),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SharpMountainPainter extends CustomPainter {
  _SharpMountainPainter({
    required this.progress,
  });

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF071A3D),
          Color(0xFF123B68),
          Color(0xFF2563A6),
          Color(0xFF6F8FAF),
          Color(0xFFD89B68),
          Color(0xFF261A2C),
        ],
        stops: <double>[
          0.0,
          0.25,
          0.48,
          0.67,
          0.82,
          1.0,
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, width, height),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      skyPaint,
    );

    _drawSun(canvas, size);
    _drawDistantMountains(canvas, size);
    _drawMainMountains(canvas, size);
    _drawMountainHighlights(canvas, size);
    _drawForeground(canvas, size);
    _drawPeople(canvas, size);
    _drawAtmosphere(canvas, size);
  }

  void _drawSun(Canvas canvas, Size size) {
    final center = Offset(
      size.width * 0.72,
      size.height * 0.39,
    );

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          Colors.white.withValues(alpha: 0.55),
          const Color(0xFFFFD89A).withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: size.width * 0.20,
        ),
      );

    canvas.drawCircle(
      center,
      size.width * 0.20,
      glowPaint,
    );

    final sunPaint = Paint()
      ..shader = const RadialGradient(
        colors: <Color>[
          Color(0xFFFFF4D0),
          Color(0xFFFFD18A),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: size.width * 0.075,
        ),
      );

    canvas.drawCircle(
      center,
      size.width * 0.075,
      sunPaint,
    );
  }

  void _drawDistantMountains(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.59)
      ..lineTo(size.width * 0.14, size.height * 0.47)
      ..lineTo(size.width * 0.25, size.height * 0.55)
      ..lineTo(size.width * 0.39, size.height * 0.42)
      ..lineTo(size.width * 0.53, size.height * 0.56)
      ..lineTo(size.width * 0.69, size.height * 0.45)
      ..lineTo(size.width * 0.83, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.43)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()
      ..color = const Color(0xFF304B68).withValues(alpha: 0.78);

    canvas.drawPath(path, paint);
  }

  void _drawMainMountains(Canvas canvas, Size size) {
    final mountainPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF142B3F),
          Color(0xFF0A1727),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          size.height * 0.42,
          size.width,
          size.height * 0.58,
        ),
      );

    final leftMountain = Path()
      ..moveTo(0, size.height * 0.75)
      ..lineTo(size.width * 0.19, size.height * 0.54)
      ..lineTo(size.width * 0.32, size.height * 0.69)
      ..lineTo(size.width * 0.43, size.height * 0.49)
      ..lineTo(size.width * 0.60, size.height * 0.75)
      ..close();

    canvas.drawPath(leftMountain, mountainPaint);

    final rightMountain = Path()
      ..moveTo(size.width * 0.42, size.height * 0.76)
      ..lineTo(size.width * 0.65, size.height * 0.47)
      ..lineTo(size.width * 0.78, size.height * 0.62)
      ..lineTo(size.width * 0.90, size.height * 0.51)
      ..lineTo(size.width, size.height * 0.69)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * 0.42, size.height)
      ..close();

    canvas.drawPath(rightMountain, mountainPaint);
  }

  void _drawMountainHighlights(Canvas canvas, Size size) {
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.13);

    final leftHighlight = Path()
      ..moveTo(size.width * 0.19, size.height * 0.54)
      ..lineTo(size.width * 0.11, size.height * 0.67)
      ..lineTo(size.width * 0.22, size.height * 0.61)
      ..lineTo(size.width * 0.29, size.height * 0.67)
      ..close();

    canvas.drawPath(leftHighlight, highlightPaint);

    final centerHighlight = Path()
      ..moveTo(size.width * 0.43, size.height * 0.49)
      ..lineTo(size.width * 0.35, size.height * 0.65)
      ..lineTo(size.width * 0.45, size.height * 0.58)
      ..lineTo(size.width * 0.52, size.height * 0.69)
      ..close();

    canvas.drawPath(centerHighlight, highlightPaint);

    final rightHighlight = Path()
      ..moveTo(size.width * 0.65, size.height * 0.47)
      ..lineTo(size.width * 0.56, size.height * 0.66)
      ..lineTo(size.width * 0.68, size.height * 0.58)
      ..lineTo(size.width * 0.75, size.height * 0.65)
      ..close();

    canvas.drawPath(rightHighlight, highlightPaint);
  }

  void _drawForeground(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF050A12);

    final path = Path()
      ..moveTo(0, size.height * 0.77)
      ..quadraticBezierTo(
        size.width * 0.20,
        size.height * 0.70,
        size.width * 0.40,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.69,
        size.width,
        size.height * 0.77,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  void _drawPeople(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF02050A);

    final baseY = size.height * 0.79;

    _drawPerson(
      canvas,
      Offset(size.width * 0.47, baseY),
      size.width * 0.07,
      paint,
      scale: 1.0,
    );

    _drawPerson(
      canvas,
      Offset(size.width * 0.58, baseY + size.height * 0.015),
      size.width * 0.06,
      paint,
      scale: 0.88,
    );
  }

  void _drawPerson(
    Canvas canvas,
    Offset position,
    double headRadius,
    Paint paint, {
    required double scale,
  }) {
    canvas.drawCircle(
      Offset(
        position.dx,
        position.dy - headRadius * 3.0,
      ),
      headRadius,
      paint,
    );

    final body = Path()
      ..moveTo(
        position.dx - headRadius * 1.2,
        position.dy - headRadius * 2.0,
      )
      ..quadraticBezierTo(
        position.dx,
        position.dy - headRadius * 2.45,
        position.dx + headRadius * 1.2,
        position.dy - headRadius * 2.0,
      )
      ..lineTo(
        position.dx + headRadius * 2.0,
        position.dy,
      )
      ..lineTo(
        position.dx - headRadius * 2.0,
        position.dy,
      )
      ..close();

    canvas.drawPath(body, paint);

    final legPaint = Paint()
      ..color = paint.color
      ..strokeWidth = headRadius * 0.95
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(
        position.dx - headRadius * 0.8,
        position.dy,
      ),
      Offset(
        position.dx - headRadius * 1.7,
        position.dy + headRadius * 1.55,
      ),
      legPaint,
    );

    canvas.drawLine(
      Offset(
        position.dx + headRadius * 0.8,
        position.dy,
      ),
      Offset(
        position.dx + headRadius * 1.7,
        position.dy + headRadius * 1.55,
      ),
      legPaint,
    );
  }

  void _drawAtmosphere(Canvas canvas, Size size) {
    final hazePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.transparent,
          Colors.white.withValues(alpha: 0.025),
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          size.height * 0.40,
          size.width,
          size.height * 0.32,
        ),
      );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height * 0.40,
        size.width,
        size.height * 0.32,
      ),
      hazePaint,
    );

    final starPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12);

    final random = math.Random(12);

    for (int i = 0; i < 18; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.32;

      canvas.drawCircle(
        Offset(x, y),
        0.8,
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SharpMountainPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}