import 'package:flutter/material.dart';

import '../../themes/app_colors.dart';

class CrescoBrand extends StatelessWidget {
  const CrescoBrand({
    super.key,
    this.showMotto = false,
    this.compact = false,
  });

  final bool showMotto;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? 34.0 : 42.0;
    final titleSize = compact ? 20.0 : 25.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                'CRESCO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              width: logoSize,
              height: logoSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: CrescoColors.brandGradient,
              ),
              child: Icon(
                Icons.chat_bubble_rounded,
                color: Colors.white,
                size: compact ? 17 : 21,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Message',
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 13 : 15,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.0,
          ),
        ),
        if (showMotto) ...[
          const SizedBox(height: 8),
          Text(
            'Private. Trusted. Connected.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ],
    );
  }
}