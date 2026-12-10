import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_price.dart';
import 'package:travex/widgets/product/product_shared.dart';
import 'package:travex/widgets/product/quantity_selector.dart';

class TravexCartItem {
  final String id;
  final String title;
  final String? imageUrl;
  final String? variantLabel;
  final String? sellerName;
  final num unitPrice;
  final num? compareAtPrice;
  final String currency;
  final int quantity;
  final int maxQuantity;

  const TravexCartItem({
    required this.id,
    required this.title,
    this.imageUrl,
    this.variantLabel,
    this.sellerName,
    required this.unitPrice,
    this.compareAtPrice,
    this.currency = 'USD',
    required this.quantity,
    this.maxQuantity = 99,
  });

  num get lineTotal => unitPrice * quantity;
}

class CartItemCard extends StatelessWidget {
  final TravexCartItem item;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final VoidCallback? onSaveForLater;
  final bool enableSwipe;

  const CartItemCard({
    super.key,
    required this.item,
    this.onQuantityChanged,
    this.onRemove,
    this.onTap,
    this.onSaveForLater,
    this.enableSwipe = true,
  });

  @override
  Widget build(BuildContext context) {
    final card = PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TravexColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TravexColors.border.withValues(alpha: 0.8)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductNetworkImage(
              url: item.imageUrl,
              width: 92,
              height: 92,
              borderRadius: BorderRadius.circular(14),
              fallbackIcon: Icons.shopping_bag_outlined,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TravexTypography.style(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  if (item.variantLabel != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.variantLabel!,
                      style: TravexTypography.style(
                        fontSize: 12,
                        color: TravexColors.textMuted,
                      ),
                    ),
                  ],
                  if (item.sellerName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.sellerName!,
                      style: TravexTypography.style(
                        fontSize: 12,
                        color: TravexColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  ProductPrice(
                    price: item.unitPrice,
                    compareAtPrice: item.compareAtPrice,
                    currency: item.currency,
                    size: ProductPriceSize.compact,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      QuantitySelector(
                        value: item.quantity,
                        min: 1,
                        max: item.maxQuantity,
                        dense: true,
                        height: 36,
                        onChanged: onQuantityChanged,
                      ),
                      const Spacer(),
                      Text(
                        formatTravexMoney(
                          item.lineTotal,
                          currency: item.currency,
                        ),
                        style: TravexTypography.style(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!enableSwipe || (onRemove == null && onSaveForLater == null)) {
      return card;
    }

    return Slidable(
      key: ValueKey(item.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.42,
        children: [
          if (onSaveForLater != null)
            SlidableAction(
              onPressed: (_) => onSaveForLater!(),
              backgroundColor: TravexColors.primary,
              foregroundColor: TravexColors.white,
              icon: Icons.bookmark_border_rounded,
              label: 'Garder',
              borderRadius: BorderRadius.circular(16),
            ),
          if (onRemove != null)
            SlidableAction(
              onPressed: (_) => onRemove!(),
              backgroundColor: TravexColors.error,
              foregroundColor: TravexColors.white,
              icon: Icons.delete_outline_rounded,
              label: 'Retirer',
              borderRadius: BorderRadius.circular(16),
            ),
        ],
      ),
      child: card,
    );
  }
}
