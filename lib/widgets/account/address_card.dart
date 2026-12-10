import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_shared.dart';

class TravexAddress {
  final String id;
  final String label;
  final String fullName;
  final String line1;
  final String? line2;
  final String city;
  final String country;
  final String? phone;
  final bool isDefault;

  const TravexAddress({
    required this.id,
    required this.label,
    required this.fullName,
    required this.line1,
    this.line2,
    required this.city,
    required this.country,
    this.phone,
    this.isDefault = false,
  });

  String get summary {
    final second = line2 == null || line2!.isEmpty ? '' : ', $line2';
    return '$line1$second · $city, $country';
  }
}

class AddressCard extends StatelessWidget {
  final TravexAddress address;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const AddressCard({
    super.key,
    required this.address,
    this.selected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? TravexColors.primary.withValues(alpha: 0.08)
              : TravexColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? TravexColors.primary : TravexColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: TravexColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: TravexColors.primaryDark,
                    size: 20,
                  ),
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
                              address.label,
                              style: TravexTypography.style(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (address.isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: TravexColors.primaryDark,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'Par défaut',
                                style: TravexTypography.style(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: TravexColors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        address.fullName,
                        style: TravexTypography.style(
                          fontSize: 13,
                          color: TravexColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: TravexColors.primary,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              address.summary,
              style: TravexTypography.style(
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (address.phone != null) ...[
              const SizedBox(height: 6),
              Text(
                address.phone!,
                style: TravexTypography.style(
                  fontSize: 13,
                  color: TravexColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (showActions && (onEdit != null || onDelete != null)) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onEdit != null)
                    TextButton(
                      onPressed: onEdit,
                      child: Text(
                        'Modifier',
                        style: TravexTypography.style(
                          fontWeight: FontWeight.w700,
                          color: TravexColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  if (onDelete != null)
                    TextButton(
                      onPressed: onDelete,
                      child: Text(
                        'Supprimer',
                        style: TravexTypography.style(
                          fontWeight: FontWeight.w700,
                          color: TravexColors.error,
                          fontSize: 13,
                        ),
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
