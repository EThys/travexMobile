import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/offline_network_image.dart';

/// Scale press feedback — réutilisable sur toute carte produit.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final BorderRadius? borderRadius;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.borderRadius,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: widget.onTap == null ? null : () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class ProductNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  const ProductNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.zero;
    final empty = ColoredBox(
      color: TravexColors.surface,
      child: Center(
        child: Icon(fallbackIcon, color: TravexColors.textMuted.withValues(alpha: 0.55), size: 28),
      ),
    );

    final image = (url == null || url!.trim().isEmpty)
        ? empty
        : OfflineNetworkImage(
            imageUrl: url!,
            width: width,
            height: height,
            fit: fit,
            placeholder: (_, __) => const _ShimmerBox(),
            errorWidget: (_, __, ___) => empty,
          );

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(width: width, height: height, child: image),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox();

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.2 + 2.4 * _c.value, 0),
              end: Alignment(-0.2 + 2.4 * _c.value, 0),
              colors: const [
                TravexColors.surface,
                Color(0xFFE8ECF2),
                TravexColors.surface,
              ],
            ),
          ),
        );
      },
    );
  }
}

class ProductBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const ProductBadge({
    super.key,
    required this.label,
    this.background = TravexColors.error,
    this.foreground = TravexColors.white,
  });

  factory ProductBadge.sale(String label) => ProductBadge(
        label: label,
        background: TravexColors.error,
      );

  factory ProductBadge.fresh(String label) => const ProductBadge(
        label: 'Nouveau',
        background: TravexColors.primaryDark,
      );

  factory ProductBadge.info(String label) => ProductBadge(
        label: label,
        background: TravexColors.primary,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

class FavoriteButton extends StatefulWidget {
  final bool liked;
  final ValueChanged<bool>? onChanged;
  final double size;

  const FavoriteButton({
    super.key,
    this.liked = false,
    this.onChanged,
    this.size = 36,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late bool _liked;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _liked = widget.liked;
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.85,
      upperBound: 1.15,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.liked != widget.liked) _liked = widget.liked;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    HapticFeedback.lightImpact();
    setState(() => _liked = !_liked);
    widget.onChanged?.call(_liked);
    await _pulse.forward();
    await _pulse.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulse,
      child: Material(
        color: TravexColors.white.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onChanged == null ? null : _toggle,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Icon(
              _liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: widget.size * 0.5,
              color: _liked ? TravexColors.error : TravexColors.textMain,
            ),
          ),
        ),
      ),
    );
  }
}

String formatTravexMoney(
  num amount, {
  String currency = 'USD',
  int? decimals,
}) {
  final code = currency.trim().toUpperCase();
  final franc = code == 'CDF' || code == 'FC';
  final places = decimals ?? (franc ? 0 : 2);
  final negative = amount < 0;
  final fixed = amount.abs().toStringAsFixed(places);
  final parts = fixed.split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  final body = parts.length > 1 ? '$whole.${parts[1]}' : whole;
  final shown = negative ? '-$body' : body;
  switch (code) {
    case 'USD':
      return '$shown \$';
    case 'EUR':
      return '$shown €';
    case 'GBP':
      return '$shown £';
    case 'CDF':
    case 'FC':
      return '$shown FC';
    default:
      return '$shown $code';
  }
}
