import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';

class ProductVariantOption {
  final String id;
  final String label;
  final Color? color;
  final bool available;
  final String? imageUrl;

  const ProductVariantOption({
    required this.id,
    required this.label,
    this.color,
    this.available = true,
    this.imageUrl,
  });
}

enum VariantSelectorStyle { chips, colors, images }

/// Sélecteur de variantes (taille, couleur, style) — réutilisable.
class VariantSelector extends StatelessWidget {
  final String title;
  final List<ProductVariantOption> options;
  final String? selectedId;
  final ValueChanged<ProductVariantOption>? onSelected;
  final VariantSelectorStyle style;
  final String? selectedLabelPrefix;

  const VariantSelector({
    super.key,
    required this.title,
    required this.options,
    this.selectedId,
    this.onSelected,
    this.style = VariantSelectorStyle.chips,
    this.selectedLabelPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final selected = options.where((o) => o.id == selectedId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: TravexScheme.of(context).text,
              ),
            ),
            if (selected != null) ...[
              const SizedBox(width: 8),
              Text(
                '${selectedLabelPrefix ?? ''}${selected.label}',
                style: TextStyle(
                  color: TravexScheme.of(context).muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((option) {
            final selectedNow = option.id == selectedId;
            switch (style) {
              case VariantSelectorStyle.colors:
                return _ColorDot(
                  option: option,
                  selected: selectedNow,
                  onTap: () => _tap(option),
                );
              case VariantSelectorStyle.images:
                return _ImageChip(
                  option: option,
                  selected: selectedNow,
                  onTap: () => _tap(option),
                );
              case VariantSelectorStyle.chips:
                return _TextChip(
                  option: option,
                  selected: selectedNow,
                  onTap: () => _tap(option),
                );
            }
          }).toList(),
        ),
      ],
    );
  }

  void _tap(ProductVariantOption option) {
    if (!option.available || onSelected == null) return;
    HapticFeedback.selectionClick();
    onSelected!(option);
  }
}

class _TextChip extends StatelessWidget {
  final ProductVariantOption option;
  final bool selected;
  final VoidCallback onTap;

  const _TextChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = option.available;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Material(
        color: selected
            ? TravexColors.primaryDark
            : enabled
                ? TravexColors.surface
                : TravexColors.chipBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? TravexColors.primaryDark
                    : enabled
                        ? TravexColors.border
                        : TravexColors.border.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              option.label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: !enabled
                    ? TravexColors.textMuted.withValues(alpha: 0.45)
                    : selected
                        ? TravexColors.white
                        : TravexColors.textMain,
                decoration: enabled ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final ProductVariantOption option;
  final bool selected;
  final VoidCallback onTap;

  const _ColorDot({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = option.color ?? TravexColors.primary;
    return GestureDetector(
      onTap: option.available ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? TravexColors.primaryDark : Colors.transparent,
            width: 2,
          ),
        ),
        child: Opacity(
          opacity: option.available ? 1 : 0.35,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: TravexColors.border),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageChip extends StatelessWidget {
  final ProductVariantOption option;
  final bool selected;
  final VoidCallback onTap;

  const _ImageChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: option.available ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? TravexColors.primary : TravexColors.border,
            width: selected ? 2 : 1,
          ),
          color: TravexColors.surface,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (option.color != null)
              ColoredBox(color: option.color!)
            else
              Center(
                child: Text(
                  option.label.isNotEmpty
                      ? option.label[0].toUpperCase()
                      : '?',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            if (!option.available)
              const ColoredBox(
                color: Color(0x66FFFFFF),
                child: Center(
                  child: Icon(Icons.block, size: 16, color: TravexColors.textMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
