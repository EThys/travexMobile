import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';

enum AppIconButtonStyle { soft, solid, ghost, outline }

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonStyle style;
  final double size;
  final Color? color;
  final Color? backgroundColor;
  final String? tooltip;
  final bool badge;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.style = AppIconButtonStyle.soft,
    this.size = 44,
    this.color,
    this.backgroundColor,
    this.tooltip,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;

    switch (style) {
      case AppIconButtonStyle.soft:
        bg = backgroundColor ?? TravexColors.surface;
        fg = color ?? TravexColors.textMain;
      case AppIconButtonStyle.solid:
        bg = backgroundColor ?? TravexColors.primaryDark;
        fg = color ?? TravexColors.white;
      case AppIconButtonStyle.ghost:
        bg = Colors.transparent;
        fg = color ?? TravexColors.textMain;
      case AppIconButtonStyle.outline:
        bg = TravexColors.white;
        fg = color ?? TravexColors.textMain;
    }

    final button = Material(
      color: bg,
      shape: style == AppIconButtonStyle.outline
          ? CircleBorder(side: BorderSide(color: TravexColors.border))
          : const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onPressed!();
              },
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: fg, size: size * 0.45),
              if (badge)
                Positioned(
                  top: size * 0.18,
                  right: size * 0.18,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: TravexColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
