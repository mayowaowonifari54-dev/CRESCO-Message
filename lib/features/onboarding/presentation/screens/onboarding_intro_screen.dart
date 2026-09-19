import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class OnboardingIntroScreen extends StatefulWidget {
  const OnboardingIntroScreen({super.key});

  @override
  State<OnboardingIntroScreen> createState() => _OnboardingIntroScreenState();
}

class _OnboardingIntroScreenState extends State<OnboardingIntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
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
                    currentStep: 1,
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
                            final progress = _controller.value;
                            final floating =
                                math.sin(progress * math.pi * 2) * 5;

                            return Transform.translate(
                              offset: Offset(0, floating),
                              child: child,
                            );
                          },
                          child: const _TrustedConnectionsArtwork(),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Connect with people',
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
                          'you trust.',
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
                        'Your conversations should feel personal, '
                        'not exposed.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.45,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const _FeaturePill(
                        icon: Icons.verified_user_rounded,
                        text: 'Built around trusted connections',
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
                        context.go('/onboarding/privacy');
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
          const Icon(
            Icons.verified_user_rounded,
            color: Color(0xFF60A5FA),
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustedConnectionsArtwork extends StatelessWidget {
  const _TrustedConnectionsArtwork();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrustedConnectionsPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _TrustedConnectionsPainter extends CustomPainter {
  const _TrustedConnectionsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2563EB).withValues(alpha: 0.24),
          const Color(0xFF7C3AED).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 175,
        ),
      );

    canvas.drawCircle(
      center,
      175,
      glow,
    );

    // Connection lines.
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.35);

    final nodes = [
      center.translate(0, -92),
      center.translate(-108, 5),
      center.translate(108, 5),
      center.translate(-55, 108),
      center.translate(55, 108),
    ];

    for (var i = 1; i < nodes.length; i++) {
      canvas.drawLine(
        nodes[0],
        nodes[i],
        linePaint,
      );
    }

    canvas.drawLine(
      nodes[1],
      nodes[3],
      linePaint,
    );

    canvas.drawLine(
      nodes[2],
      nodes[4],
      linePaint,
    );

    // Animated-looking communication pulses.
    final pulsePaint = Paint()
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.9);

    for (final node in nodes) {
      canvas.drawCircle(
        node,
        4,
        pulsePaint,
      );
    }

    // Central trusted connection.
    final centralGlow = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFF60A5FA),
          Color(0xFF2563EB),
          Color(0xFF1D4ED8),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: 54,
        ),
      );

    canvas.drawCircle(
      center,
      50,
      centralGlow,
    );

    final centralRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.25);

    canvas.drawCircle(
      center,
      60,
      centralRing,
    );

    // Person icon.
    final personPaint = Paint()
      ..color = Colors.white;

    canvas.drawCircle(
      center.translate(0, -10),
      13,
      personPaint,
    );

    final bodyPath = Path();

    bodyPath.moveTo(
      center.dx - 24,
      center.dy + 27,
    );

    bodyPath.quadraticBezierTo(
      center.dx - 22,
      center.dy - 2,
      center.dx,
      center.dy - 2,
    );

    bodyPath.quadraticBezierTo(
      center.dx + 22,
      center.dy - 2,
      center.dx + 24,
      center.dy + 27,
    );

    bodyPath.close();

    canvas.drawPath(
      bodyPath,
      personPaint,
    );

    // Small message bubbles around the network.
    _bubble(
      canvas,
      nodes[1].translate(-20, -22),
      const Color(0xFF7C3AED),
    );

    _bubble(
      canvas,
      nodes[2].translate(19, -20),
      const Color(0xFF2563EB),
    );

    _bubble(
      canvas,
      nodes[3].translate(-12, 19),
      const Color(0xFFF97316),
    );

    _bubble(
      canvas,
      nodes[4].translate(12, 19),
      const Color(0xFF7C3AED),
    );

    // Small verification badges.
    _checkBadge(
      canvas,
      nodes[1].translate(26, 24),
    );

    _checkBadge(
      canvas,
      nodes[2].translate(-26, 24),
    );
  }

  void _bubble(
    Canvas canvas,
    Offset center,
    Color color,
  ) {
    final paint = Paint()..color = color;

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: 35,
        height: 27,
      ),
      const Radius.circular(10),
    );

    canvas.drawRRect(
      rect,
      paint,
    );

    final tail = Path()
      ..moveTo(
        center.dx - 6,
        center.dy + 12,
      )
      ..lineTo(
        center.dx - 12,
        center.dy + 20,
      )
      ..lineTo(
        center.dx + 1,
        center.dy + 12,
      )
      ..close();

    canvas.drawPath(
      tail,
      paint,
    );

    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9);

    for (var i = -1; i <= 1; i++) {
      canvas.drawCircle(
        center.translate(i * 6.5, 0),
        2.2,
        dotPaint,
      );
    }
  }

  void _checkBadge(
    Canvas canvas,
    Offset center,
  ) {
    final paint = Paint()
      ..color = const Color(0xFF22C55E);

    canvas.drawCircle(
      center,
      10,
      paint,
    );

    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(
        center.dx - 4,
        center.dy,
      )
      ..lineTo(
        center.dx - 1,
        center.dy + 3,
      )
      ..lineTo(
        center.dx + 5,
        center.dy - 4,
      );

    canvas.drawPath(
      path,
      checkPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}