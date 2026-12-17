import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum CategoryCardStyle { circle, tile, pill }

/// Carte catégorie marketplace — cercle (story), tuile, ou pill.
class CategoryCard extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final String? emoji;
  final Color? accent;
  final int? itemCount;
  final CategoryCardStyle style;
  final bool selected;
  final VoidCallback? onTap;
  final double size;
  final int animationIndex;

  const CategoryCard({
    super.key,
    required this.label,
    this.imageUrl,
    this.emoji,
    this.accent,
    this.itemCount,
    this.style = CategoryCardStyle.circle,
    this.selected = false,
    this.onTap,
    this.size = 72,
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final child = switch (style) {
      CategoryCardStyle.circle => _Circle(data: this),
      CategoryCardStyle.tile => _Tile(data: this),
      CategoryCardStyle.pill => _Pill(data: this),
    };

    return PressableScale(onTap: onTap, child: child)
        .animate(delay: (35 * animationIndex).ms)
        .fadeIn(duration: 280.ms)
        .scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1, 1),
          duration: 320.ms,
          curve: Curves.easeOutBack,
        );
  }
}

class _Circle extends StatelessWidget {
  final CategoryCard data;
  const _Circle({required this.data});

  @override
  Widget build(BuildContext context) {
    final accent = data.accent ?? TravexColors.primary;
    return SizedBox(
      width: data.size + 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: data.selected
                  ? LinearGradient(colors: [accent, TravexColors.primaryLight])
                  : null,
              border: data.selected
                  ? null
                  : Border.all(color: TravexColors.border, width: 1.4),
            ),
            child: Container(
              width: data.size,
              height: data.size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: TravexColors.white,
              ),
              padding: const EdgeInsets.all(3),
              child: ClipOval(
                child: data.imageUrl != null
                    ? ProductNetworkImage(
                        url: data.imageUrl,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.category_outlined,
                      )
                    : ColoredBox(
                        color: (data.accent ?? TravexColors.primary)
                            .withValues(alpha: 0.12),
                        child: Center(
                          child: Text(
                            data.emoji ??
                                (data.label.isNotEmpty
                                    ? data.label[0].toUpperCase()
                                    : '?'),
                            style: TextStyle(fontSize: data.size * 0.34),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: data.selected ? FontWeight.w800 : FontWeight.w600,
              color: data.selected
                  ? TravexColors.primaryDark
                  : TravexColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final CategoryCard data;
  const _Tile({required this.data});

  @override
  Widget build(BuildContext context) {
    final accent = data.accent ?? TravexColors.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 108,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.16),
            TravexColors.surface,
          ],
        ),
        border: Border.all(
          color: data.selected ? accent : TravexColors.border.withValues(alpha: 0.7),
          width: data.selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (data.imageUrl != null)
            Positioned(
              right: -8,
              bottom: -12,
              child: Opacity(
                opacity: 0.9,
                child: ProductNetworkImage(
                  url: data.imageUrl,
                  width: 84,
                  height: 84,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.emoji != null)
                  Text(data.emoji!, style: const TextStyle(fontSize: 22)),
                const Spacer(),
                Text(
                  data.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: TravexColors.textMain,
                  ),
                ),
                if (data.itemCount != null)
                  Text(
                    '${data.itemCount} articles',
                    style: const TextStyle(
                      fontSize: 11,
                      color: TravexColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final CategoryCard data;
  const _Pill({required this.data});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: data.selected ? TravexColors.primaryDark : TravexColors.chipBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (data.emoji != null) ...[
            Text(data.emoji!, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
          ],
          Text(
            data.label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: data.selected ? TravexColors.white : TravexColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
