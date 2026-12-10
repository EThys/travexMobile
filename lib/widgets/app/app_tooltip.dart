import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class AppTooltip extends StatelessWidget {
  final String message;
  final Widget child;
  final bool preferBelow;

  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      preferBelow: preferBelow,
      waitDuration: const Duration(milliseconds: 350),
      decoration: BoxDecoration(
        color: TravexColors.primaryDark,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: TravexTypography.style(
        color: TravexColors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      child: child,
    );
  }
}
