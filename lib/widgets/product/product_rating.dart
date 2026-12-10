import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';

/// Note étoiles — affichage seul ou interactif (avis).
class ProductRating extends StatelessWidget {
  final double rating;
  final int? reviewCount;
  final double iconSize;
  final bool interactive;
  final ValueChanged<double>? onRated;
  final bool showValue;
  final Color? filledColor;
  final Color? emptyColor;

  const ProductRating({
    super.key,
    required this.rating,
    this.reviewCount,
    this.iconSize = 16,
    this.interactive = false,
    this.onRated,
    this.showValue = true,
    this.filledColor,
    this.emptyColor,
  });

  @override
  Widget build(BuildContext context) {
    final filled = filledColor ?? TravexColors.warning;
    final empty = emptyColor ?? TravexColors.border;
    final clamped = rating.clamp(0, 5).toDouble();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          _Star(
            index: i,
            rating: clamped,
            size: iconSize,
            filled: filled,
            empty: empty,
            interactive: interactive,
            onTap: interactive
                ? () {
                    HapticFeedback.selectionClick();
                    onRated?.call(i.toDouble());
                  }
                : null,
          ),
        if (showValue) ...[
          const SizedBox(width: 6),
          Text(
            clamped.toStringAsFixed(1),
            style: TextStyle(
              fontSize: iconSize * 0.85,
              fontWeight: FontWeight.w700,
              color: TravexColors.textMain,
            ),
          ),
        ],
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: TextStyle(
              fontSize: iconSize * 0.8,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _Star extends StatelessWidget {
  final int index;
  final double rating;
  final double size;
  final Color filled;
  final Color empty;
  final bool interactive;
  final VoidCallback? onTap;

  const _Star({
    required this.index,
    required this.rating,
    required this.size,
    required this.filled,
    required this.empty,
    required this.interactive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    if (rating >= index) {
      icon = Icons.star_rounded;
    } else if (rating >= index - 0.5) {
      icon = Icons.star_half_rounded;
    } else {
      icon = Icons.star_border_rounded;
    }

    final star = Icon(
      icon,
      size: size,
      color: rating >= index - 0.5 ? filled : empty,
    );

    if (!interactive) return star;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: star,
      ),
    );
  }
}
