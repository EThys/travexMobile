import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum ProductPriceSize { compact, medium, large }

/// Prix produit réutilisable : actuel, barré, % promo, devise.
class ProductPrice extends StatelessWidget {
  final num price;
  final num? compareAtPrice;
  final String currency;
  final ProductPriceSize size;
  final bool showDiscountBadge;
  final CrossAxisAlignment alignment;
  final Color? priceColor;

  const ProductPrice({
    super.key,
    required this.price,
    this.compareAtPrice,
    this.currency = 'USD',
    this.size = ProductPriceSize.medium,
    this.showDiscountBadge = true,
    this.alignment = CrossAxisAlignment.start,
    this.priceColor,
  });

  bool get _hasDiscount =>
      compareAtPrice != null && compareAtPrice! > price;

  int? get _discountPercent {
    if (!_hasDiscount) return null;
    return (((compareAtPrice! - price) / compareAtPrice!) * 100).round();
  }

  double get _priceFont {
    switch (size) {
      case ProductPriceSize.compact:
        return 14;
      case ProductPriceSize.medium:
        return 18;
      case ProductPriceSize.large:
        return 26;
    }
  }

  double get _compareFont {
    switch (size) {
      case ProductPriceSize.compact:
        return 11;
      case ProductPriceSize.medium:
        return 13;
      case ProductPriceSize.large:
        return 15;
    }
  }

  @override
  Widget build(BuildContext context) {
    final discount = _discountPercent;

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatTravexMoney(price, currency: currency),
              style: TextStyle(
                fontSize: _priceFont,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: priceColor ??
                    (_hasDiscount ? TravexColors.error : TravexColors.textMain),
              ),
            ),
            if (_hasDiscount && showDiscountBadge && discount != null) ...[
              const SizedBox(width: 8),
              ProductBadge.sale('-$discount%'),
            ],
          ],
        ),
        if (_hasDiscount) ...[
          const SizedBox(height: 2),
          Text(
            formatTravexMoney(compareAtPrice!, currency: currency),
            style: TextStyle(
              fontSize: _compareFont,
              color: TravexColors.textMuted,
              decoration: TextDecoration.lineThrough,
              decorationColor: TravexColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
