import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

enum AppButtonVariant { primary, secondary, soft, danger, ghost }
enum AppButtonSize { small, medium, large }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expanded;
  final bool enabled;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.loading = false,
    this.expanded = true,
    this.enabled = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  double get _height {
    switch (widget.size) {
      case AppButtonSize.small:
        return 40;
      case AppButtonSize.medium:
        return 46;
      case AppButtonSize.large:
        return 52;
    }
  }

  double get _radius {
    switch (widget.size) {
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 18;
      case AppButtonSize.large:
        return 28;
    }
  }

  Color get _bg {
    if (!widget.enabled || widget.onPressed == null) return TravexColors.border;
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return TravexColors.primaryDark;
      case AppButtonVariant.secondary:
        return TravexColors.primary;
      case AppButtonVariant.soft:
        return TravexColors.surface;
      case AppButtonVariant.danger:
        return TravexColors.error;
      case AppButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color get _fg {
    if (!widget.enabled || widget.onPressed == null) return TravexColors.textMuted;
    switch (widget.variant) {
      case AppButtonVariant.soft:
      case AppButtonVariant.ghost:
        return TravexColors.textMain;
      default:
        return TravexColors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedOpacity(
      opacity: _pressed ? 0.72 : 1,
      duration: const Duration(milliseconds: 90),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: _height,
        width: widget.expanded ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal: widget.expanded ? 18 : 18,
        ),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(_radius),
          border: widget.variant == AppButtonVariant.ghost
              ? Border.all(color: TravexColors.border)
              : null,
        ),
        alignment: Alignment.center,
        child: widget.loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: _fg,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 18, color: _fg),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.label,
                    style: TravexTypography.style(
                      fontSize: widget.size == AppButtonSize.small ? 13 : 15,
                      fontWeight: FontWeight.w700,
                      color: _fg,
                    ),
                  ),
                ],
              ),
      ),
    );

    return GestureDetector(
      onTap: (!widget.enabled || widget.loading || widget.onPressed == null)
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onPressed!();
            },
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: child,
    );
  }
}
