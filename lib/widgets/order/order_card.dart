import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/order/order_status.dart';
import 'package:travex/widgets/product/product_shared.dart';

class TravexOrderSummary {
  final String id;
  final String orderNumber;
  final DateTime createdAt;
  final TravexOrderStatus status;
  final num total;
  final String currency;
  final int itemCount;
  final List<String> previewImageUrls;
  final String? sellerName;

  const TravexOrderSummary({
    required this.id,
    required this.orderNumber,
    required this.createdAt,
    required this.status,
    required this.total,
    this.currency = 'USD',
    required this.itemCount,
    this.previewImageUrls = const [],
    this.sellerName,
  });
}

class OrderCard extends StatelessWidget {
  final TravexOrderSummary order;
  final VoidCallback? onTap;
  final VoidCallback? onTrack;
  final VoidCallback? onReorder;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onTrack,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TravexColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TravexColors.border.withValues(alpha: 0.85)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: TravexTypography.style(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(order.createdAt),
                        style: TravexTypography.style(
                          fontSize: 12,
                          color: TravexColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                OrderStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                ...List.generate(order.previewImageUrls.take(3).length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                    child: ProductNetworkImage(
                      url: order.previewImageUrls[i],
                      width: 52,
                      height: 52,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }),
                if (order.previewImageUrls.length > 3) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: TravexColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '+${order.previewImageUrls.length - 3}',
                      style: TravexTypography.style(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatTravexMoney(order.total, currency: order.currency),
                      style: TravexTypography.style(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: TravexColors.primaryDark,
                      ),
                    ),
                    Text(
                      '${order.itemCount} article${order.itemCount > 1 ? 's' : ''}',
                      style: TravexTypography.style(
                        fontSize: 12,
                        color: TravexColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (order.sellerName != null) ...[
              const SizedBox(height: 10),
              Text(
                'Vendu par ${order.sellerName}',
                style: TravexTypography.style(
                  fontSize: 12,
                  color: TravexColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (onTrack != null || onReorder != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onTrack != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onTrack,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Suivre'),
                      ),
                    ),
                  if (onTrack != null && onReorder != null)
                    const SizedBox(width: 10),
                  if (onReorder != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onReorder,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Recommander'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }
}
