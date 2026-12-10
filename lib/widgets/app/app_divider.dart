import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class AppDivider extends StatelessWidget {
  final String? label;
  final double spacing;
  final Color? color;

  const AppDivider({
    super.key,
    this.label,
    this.spacing = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Divider(color: color ?? TravexColors.border, height: 1),
    );

    if (label == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: spacing),
        child: Divider(color: color ?? TravexColors.border),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label!,
              style: TravexTypography.style(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: TravexColors.textMuted,
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
