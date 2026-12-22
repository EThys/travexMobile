import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_shared.dart';
import 'package:travex/widgets/product/quantity_selector.dart';

class TravexCartItem {
  final String id;
  final String title;
  final String? imageUrl;
  final String? variantLabel;
  final String? priceHint;
  final String? sellerName;
  final num unitPrice;
  final num? compareAtPrice;
  final String currency;
  final int quantity;
  final int maxQuantity;
  final num? subtotal;

  const TravexCartItem({
    required this.id,
    required this.title,
    this.imageUrl,
    this.variantLabel,
    this.priceHint,
    this.sellerName,
    required this.unitPrice,
    this.compareAtPrice,
    this.currency = 'USD',
    required this.quantity,
    this.maxQuantity = 99,
    this.subtotal,
  });

  num get lineTotal => subtotal ?? unitPrice * quantity;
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
    final colors = TravexScheme.of(context);
    final card = PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductNetworkImage(
              url: item.imageUrl,
              width: 92,
              height: 112,
              borderRadius: BorderRadius.circular(16),
              fallbackIcon: Icons.shopping_bag_outlined,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TravexTypography.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.2,
                            color: colors.text,
                          ),
                        ),
                      ),
                      if (onRemove != null)
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            onPressed: onRemove,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: colors.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (item.variantLabel != null &&
                      item.variantLabel!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.variantLabel!,
                        style: TravexTypography.style(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                  if (item.sellerName != null &&
                      item.sellerName!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 13,
                          color: TravexColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.sellerName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TravexTypography.style(
                              fontSize: 12,
                              color: TravexColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (item.priceHint != null &&
                          item.priceHint!.trim().isNotEmpty)
                        item.priceHint!,
                      'Unitaire ${formatTravexMoney(item.unitPrice, currency: item.currency)}',
                    ].join(' · '),
                    style: TravexTypography.style(
                      fontSize: 12,
                      color: colors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      QuantitySelector(
                        value: item.quantity,
                        min: 1,
                        max: item.maxQuantity,
                        dense: true,
                        height: 34,
                        onChanged: onQuantityChanged,
                      ),
                      const Spacer(),
                      Text(
                        formatTravexMoney(
                          item.lineTotal,
                          currency: item.currency,
                        ),
                        style: TravexTypography.style(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          color: colors.text,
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
