import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/order/order_status.dart';
import 'package:travex/widgets/product/product_shared.dart';

class TravexParcel {
  final String id;
  final String trackingCode;
  final String carrier;
  final TravexOrderStatus status;
  final String origin;
  final String destination;
  final DateTime? estimatedDelivery;
  final int itemCount;
  final String? pickupCode;

  const TravexParcel({
    required this.id,
    required this.trackingCode,
    required this.carrier,
    required this.status,
    required this.origin,
    required this.destination,
    this.estimatedDelivery,
    this.itemCount = 1,
    this.pickupCode,
  });
}

class ParcelCard extends StatelessWidget {
  final TravexParcel parcel;
  final VoidCallback? onTap;
  final VoidCallback? onCopyTracking;

  const ParcelCard({
    super.key,
    required this.parcel,
    this.onTap,
    this.onCopyTracking,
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: TravexColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.inventory_2_rounded,
                    color: TravexColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parcel.carrier,
                        style: TravexTypography.style(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${parcel.itemCount} colis · ${parcel.origin} → ${parcel.destination}',
                        style: TravexTypography.style(
                          fontSize: 12,
                          color: TravexColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                OrderStatusChip(status: parcel.status, dense: true),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: TravexColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'N° de suivi',
                          style: TravexTypography.style(
                            fontSize: 11,
                            color: TravexColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          parcel.trackingCode,
                          style: TravexTypography.style(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: parcel.trackingCode),
                      );
                      onCopyTracking?.call();
                      HapticFeedback.selectionClick();
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    color: TravexColors.primaryDark,
                  ),
                ],
              ),
            ),
            if (parcel.estimatedDelivery != null || parcel.pickupCode != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (parcel.estimatedDelivery != null)
                    Expanded(
                      child: Text(
                        'ETA ${_fmt(parcel.estimatedDelivery!)}',
                        style: TravexTypography.style(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: TravexColors.primary,
                        ),
                      ),
                    ),
                  if (parcel.pickupCode != null)
                    Text(
                      'Code: ${parcel.pickupCode}',
                      style: TravexTypography.style(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: TravexColors.primaryDark,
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

  String _fmt(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm';
  }
}
