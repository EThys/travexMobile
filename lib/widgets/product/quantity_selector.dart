import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';

/// Sélecteur +/- quantité, animé et borné.
class QuantitySelector extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final double height;
  final bool dense;

  const QuantitySelector({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 1,
    this.max = 99,
    this.height = 44,
    this.dense = false,
  });

  void _set(int next) {
    if (onChanged == null) return;
    final clamped = next.clamp(min, max);
    if (clamped == value) return;
    HapticFeedback.selectionClick();
    onChanged!(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final canDec = value > min && onChanged != null;
    final canInc = value < max && onChanged != null;
    final btnSize = dense ? 32.0 : height;

    final colors = TravexScheme.of(context);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyBtn(
            icon: Icons.remove_rounded,
            enabled: canDec,
            size: btnSize,
            onTap: () => _set(value - 1),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: SizedBox(
              key: ValueKey(value),
              width: dense ? 28 : 36,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: dense ? 14 : 16,
                  color: colors.text,
                ),
              ),
            ),
          ),
          _QtyBtn(
            icon: Icons.add_rounded,
            enabled: canInc,
            size: btnSize,
            onTap: () => _set(value + 1),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final double size;
  final VoidCallback onTap;

  const _QtyBtn({
    required this.icon,
    required this.enabled,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? TravexScheme.of(context).text
                : TravexScheme.of(context).line,
          ),
        ),
      ),
    );
  }
}
