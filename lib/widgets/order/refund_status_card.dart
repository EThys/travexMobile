import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum TravexRefundStatus { requested, reviewing, approved, processing, completed, rejected }

extension TravexRefundStatusX on TravexRefundStatus {
  String get label {
    switch (this) {
      case TravexRefundStatus.requested:
        return 'Demandé';
      case TravexRefundStatus.reviewing:
        return 'En revue';
      case TravexRefundStatus.approved:
        return 'Approuvé';
      case TravexRefundStatus.processing:
        return 'En cours';
      case TravexRefundStatus.completed:
        return 'Remboursé';
      case TravexRefundStatus.rejected:
        return 'Refusé';
    }
  }

  Color get color {
    switch (this) {
      case TravexRefundStatus.requested:
      case TravexRefundStatus.reviewing:
        return TravexColors.warning;
      case TravexRefundStatus.approved:
      case TravexRefundStatus.processing:
        return TravexColors.primary;
      case TravexRefundStatus.completed:
        return TravexColors.success;
      case TravexRefundStatus.rejected:
        return TravexColors.error;
    }
  }
}

class TravexRefund {
  final String id;
  final String orderNumber;
  final TravexRefundStatus status;
  final num amount;
  final String currency;
  final String reason;
  final DateTime updatedAt;
  final String? method;

  const TravexRefund({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.amount,
    this.currency = 'USD',
    required this.reason,
    required this.updatedAt,
    this.method,
  });
}

class RefundStatusCard extends StatelessWidget {
  final TravexRefund refund;
  final VoidCallback? onTap;

  const RefundStatusCard({
    super.key,
    required this.refund,
    this.onTap,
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
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: refund.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.replay_circle_filled_rounded,
                    color: refund.status.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Remboursement ${refund.orderNumber}',
                        style: TravexTypography.style(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        refund.reason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TravexTypography.style(
                          fontSize: 12,
                          color: TravexColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: refund.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    refund.status.label,
                    style: TravexTypography.style(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: refund.status.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  formatTravexMoney(refund.amount, currency: refund.currency),
                  style: TravexTypography.style(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: TravexColors.primaryDark,
                  ),
                ),
                const Spacer(),
                if (refund.method != null)
                  Text(
                    refund.method!,
                    style: TravexTypography.style(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TravexColors.textMuted,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
