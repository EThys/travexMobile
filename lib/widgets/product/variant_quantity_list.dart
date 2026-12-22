import 'package:flutter/material.dart';
import 'package:travex/models/product_variant_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_shared.dart';
import 'package:travex/widgets/product/quantity_selector.dart';

/// Quantités par variante : plusieurs variantes du même article peuvent partir ensemble.
class VariantQuantityList extends StatelessWidget {
  final List<ProductVariantModel> variants;
  final Map<int, int> quantities;
  final Map<int, int> inCart;
  final num productPrice;
  final String currency;
  final void Function(int variantId, int quantity) onChanged;

  const VariantQuantityList({
    super.key,
    required this.variants,
    required this.quantities,
    required this.inCart,
    required this.productPrice,
    required this.currency,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Variantes',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Indiquez la quantité de chaque variante. Les prix restent dans la devise de l’article.',
          style: TextStyle(
            color: colors.muted,
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < variants.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _VariantRow(
            variant: variants[i],
            quantity: quantities[variants[i].id] ?? 0,
            already: inCart[variants[i].id] ?? 0,
            productPrice: productPrice,
            currency: currency,
            onChanged: (value) => onChanged(variants[i].id, value),
          ),
        ],
      ],
    );
  }
}

class _VariantRow extends StatelessWidget {
  final ProductVariantModel variant;
  final int quantity;
  final int already;
  final num productPrice;
  final String currency;
  final ValueChanged<int> onChanged;

  const _VariantRow({
    required this.variant,
    required this.quantity,
    required this.already,
    required this.productPrice,
    required this.currency,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final selected = quantity > 0;
    final price = variant.chargedPrice(productPrice);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? TravexColors.primary : colors.line,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  variant.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: colors.text,
                  ),
                ),
              ),
              Text(
                formatTravexMoney(price, currency: currency),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: colors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            variant.usesProductPrice
                ? 'Prix de l’article'
                : 'Prix de la variante',
            style: TextStyle(
              color: colors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (already > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Déjà $already dans le panier',
              style: const TextStyle(
                color: TravexColors.primaryDark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: QuantitySelector(
              value: quantity,
              min: 0,
              max: 999,
              dense: true,
              height: 36,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
