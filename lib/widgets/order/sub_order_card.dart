import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/order/order_status.dart';
import 'package:travex/widgets/product/product_shared.dart';

class TravexSubOrder {
  final String id;
  final String sellerName;
  final bool sellerVerified;
  final TravexOrderStatus status;
  final num total;
  final String currency;
  final int itemCount;
  final String? imageUrl;
  final String? etaLabel;

  const TravexSubOrder({
    required this.id,
    required this.sellerName,
    this.sellerVerified = false,
    required this.status,
    required this.total,
    this.currency = 'USD',
    required this.itemCount,
    this.imageUrl,
    this.etaLabel,
  });
}

/// Sous-commande par vendeur (split checkout marketplace).
class SubOrderCard extends StatelessWidget {
  final TravexSubOrder subOrder;
  final VoidCallback? onTap;
  final VoidCallback? onMessageSeller;

  const SubOrderCard({
    super.key,
    required this.subOrder,
    this.onTap,
    this.onMessageSeller,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TravexColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            ProductNetworkImage(
              url: subOrder.imageUrl,
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(14),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          subOrder.sellerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TravexTypography.style(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (subOrder.sellerVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: TravexColors.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  OrderStatusChip(status: subOrder.status, dense: true),
                  const SizedBox(height: 6),
                  Text(
                    '${subOrder.itemCount} art. · ${formatTravexMoney(subOrder.total, currency: subOrder.currency)}'
                    '${subOrder.etaLabel == null ? '' : ' · ${subOrder.etaLabel}'}',
                    style: TravexTypography.style(
                      fontSize: 12,
                      color: TravexColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onMessageSeller != null)
              IconButton(
                onPressed: onMessageSeller,
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                color: TravexColors.primaryDark,
              ),
          ],
        ),
      ),
    );
  }
}
