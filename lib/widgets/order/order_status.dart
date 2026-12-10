import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

enum TravexOrderStatus {
  pending,
  paid,
  processing,
  shipped,
  inTransit,
  delivered,
  cancelled,
  refunded,
  disputed,
}

extension TravexOrderStatusX on TravexOrderStatus {
  String get label {
    switch (this) {
      case TravexOrderStatus.pending:
        return 'En attente';
      case TravexOrderStatus.paid:
        return 'Payée';
      case TravexOrderStatus.processing:
        return 'Préparation';
      case TravexOrderStatus.shipped:
        return 'Expédiée';
      case TravexOrderStatus.inTransit:
        return 'En transit';
      case TravexOrderStatus.delivered:
        return 'Livrée';
      case TravexOrderStatus.cancelled:
        return 'Annulée';
      case TravexOrderStatus.refunded:
        return 'Remboursée';
      case TravexOrderStatus.disputed:
        return 'Litige';
    }
  }

  Color get color {
    switch (this) {
      case TravexOrderStatus.pending:
        return TravexColors.warning;
      case TravexOrderStatus.paid:
      case TravexOrderStatus.processing:
        return TravexColors.primary;
      case TravexOrderStatus.shipped:
      case TravexOrderStatus.inTransit:
        return const Color(0xFF38BDF8);
      case TravexOrderStatus.delivered:
        return TravexColors.success;
      case TravexOrderStatus.cancelled:
      case TravexOrderStatus.disputed:
        return TravexColors.error;
      case TravexOrderStatus.refunded:
        return TravexColors.primaryDark;
    }
  }

  IconData get icon {
    switch (this) {
      case TravexOrderStatus.pending:
        return Icons.schedule_rounded;
      case TravexOrderStatus.paid:
        return Icons.payments_rounded;
      case TravexOrderStatus.processing:
        return Icons.inventory_2_rounded;
      case TravexOrderStatus.shipped:
        return Icons.local_shipping_rounded;
      case TravexOrderStatus.inTransit:
        return Icons.flight_takeoff_rounded;
      case TravexOrderStatus.delivered:
        return Icons.check_circle_rounded;
      case TravexOrderStatus.cancelled:
        return Icons.cancel_rounded;
      case TravexOrderStatus.refunded:
        return Icons.replay_rounded;
      case TravexOrderStatus.disputed:
        return Icons.gavel_rounded;
    }
  }
}

class OrderStatusChip extends StatelessWidget {
  final TravexOrderStatus status;
  final bool dense;

  const OrderStatusChip({
    super.key,
    required this.status,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: dense ? 13 : 14, color: status.color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TravexTypography.style(
              fontSize: dense ? 11 : 12,
              fontWeight: FontWeight.w800,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
