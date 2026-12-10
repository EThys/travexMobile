import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/app/app_button.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum TravexDisputeStatus {
  opened,
  awaitingSeller,
  underReview,
  resolvedBuyer,
  resolvedSeller,
  closed,
}

extension TravexDisputeStatusX on TravexDisputeStatus {
  String get label {
    switch (this) {
      case TravexDisputeStatus.opened:
        return 'Ouvert';
      case TravexDisputeStatus.awaitingSeller:
        return 'Attente vendeur';
      case TravexDisputeStatus.underReview:
        return 'Sous revue';
      case TravexDisputeStatus.resolvedBuyer:
        return 'Tranché (acheteur)';
      case TravexDisputeStatus.resolvedSeller:
        return 'Tranché (vendeur)';
      case TravexDisputeStatus.closed:
        return 'Clos';
    }
  }

  Color get color {
    switch (this) {
      case TravexDisputeStatus.opened:
      case TravexDisputeStatus.awaitingSeller:
        return TravexColors.warning;
      case TravexDisputeStatus.underReview:
        return const Color(0xFF38BDF8);
      case TravexDisputeStatus.resolvedBuyer:
      case TravexDisputeStatus.resolvedSeller:
        return TravexColors.success;
      case TravexDisputeStatus.closed:
        return TravexColors.textMuted;
    }
  }
}

class TravexDispute {
  final String id;
  final String orderNumber;
  final TravexDisputeStatus status;
  final String reason;
  final DateTime openedAt;
  final String? lastUpdate;

  const TravexDispute({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.reason,
    required this.openedAt,
    this.lastUpdate,
  });
}

class DisputeStatusCard extends StatelessWidget {
  final TravexDispute dispute;
  final VoidCallback? onTap;
  final VoidCallback? onOpenChat;
  final VoidCallback? onAddEvidence;

  const DisputeStatusCard({
    super.key,
    required this.dispute,
    this.onTap,
    this.onOpenChat,
    this.onAddEvidence,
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
                    color: dispute.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.gavel_rounded, color: dispute.status.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Litige ${dispute.orderNumber}',
                        style: TravexTypography.style(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        dispute.reason,
                        maxLines: 2,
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
                    color: dispute.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    dispute.status.label,
                    style: TravexTypography.style(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: dispute.status.color,
                    ),
                  ),
                ),
              ],
            ),
            if (dispute.lastUpdate != null) ...[
              const SizedBox(height: 12),
              Text(
                dispute.lastUpdate!,
                style: TravexTypography.style(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: TravexColors.primaryDark,
                ),
              ),
            ],
            if (onOpenChat != null || onAddEvidence != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (onOpenChat != null)
                    Expanded(
                      child: AppButton(
                        label: 'Discussion',
                        icon: Icons.chat_bubble_outline_rounded,
                        variant: AppButtonVariant.soft,
                        size: AppButtonSize.medium,
                        onPressed: onOpenChat,
                      ),
                    ),
                  if (onOpenChat != null && onAddEvidence != null)
                    const SizedBox(width: 10),
                  if (onAddEvidence != null)
                    Expanded(
                      child: AppButton(
                        label: 'Preuve',
                        icon: Icons.attach_file_rounded,
                        size: AppButtonSize.medium,
                        onPressed: onAddEvidence,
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
}
