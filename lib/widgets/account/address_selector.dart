import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/account/address_card.dart';
import 'package:travex/widgets/app/app_button.dart';
import 'package:travex/widgets/app/app_empty_state.dart';

class AddressSelector extends StatelessWidget {
  final List<TravexAddress> addresses;
  final String? selectedId;
  final ValueChanged<TravexAddress>? onSelected;
  final VoidCallback? onAdd;
  final ValueChanged<TravexAddress>? onEdit;
  final ValueChanged<TravexAddress>? onDelete;
  final String title;

  const AddressSelector({
    super.key,
    required this.addresses,
    this.selectedId,
    this.onSelected,
    this.onAdd,
    this.onEdit,
    this.onDelete,
    this.title = 'Adresse de livraison',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TravexTypography.style(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (onAdd != null)
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  'Ajouter',
                  style: TravexTypography.style(
                    fontWeight: FontWeight.w700,
                    color: TravexColors.primary,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (addresses.isEmpty)
          AppEmptyState(
            emoji: '📍',
            title: 'Aucune adresse',
            subtitle: 'Ajoutez une adresse pour livrer vos commandes Travex.',
            actionLabel: onAdd == null ? null : 'Ajouter une adresse',
            onAction: onAdd,
          )
        else
          ...addresses.map((address) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AddressCard(
                address: address,
                selected: address.id == selectedId,
                onTap: onSelected == null ? null : () => onSelected!(address),
                onEdit: onEdit == null ? null : () => onEdit!(address),
                onDelete: onDelete == null ? null : () => onDelete!(address),
              ),
            );
          }),
        if (addresses.isNotEmpty && onAdd != null) ...[
          const SizedBox(height: 4),
          AppButton(
            label: 'Nouvelle adresse',
            icon: Icons.add_location_alt_rounded,
            variant: AppButtonVariant.soft,
            onPressed: onAdd,
          ),
        ],
      ],
    );
  }
}
