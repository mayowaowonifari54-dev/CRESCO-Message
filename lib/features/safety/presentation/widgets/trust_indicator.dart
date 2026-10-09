import 'package:flutter/material.dart';
import '../../models/safety_models.dart';

class TrustIndicator extends StatelessWidget {
  const TrustIndicator({super.key, required this.level, this.compact = false});
  final TrustLevel level;
  final bool compact;

  String get label => switch (level) {
        TrustLevel.trusted => 'Trusted',
        TrustLevel.known => 'Known',
        TrustLevel.unknown => 'Unknown',
        TrustLevel.suspicious => 'Caution',
      };

  Color get color => switch (level) {
        TrustLevel.trusted => Colors.green,
        TrustLevel.known => Colors.blue,
        TrustLevel.unknown => Colors.orange,
        TrustLevel.suspicious => Colors.redAccent,
      };

  IconData get icon => switch (level) {
        TrustLevel.trusted => Icons.verified_rounded,
        TrustLevel.known => Icons.person_outline_rounded,
        TrustLevel.unknown => Icons.help_outline_rounded,
        TrustLevel.suspicious => Icons.warning_amber_rounded,
      };

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 14 : 16, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}
