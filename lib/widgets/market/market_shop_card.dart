import 'package:flutter/material.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Carte boutique du Market : visuel, nom, lieu et publications.
class MarketShopCard extends StatelessWidget {
  final ShopModel shop;
  final VoidCallback onTap;
  final bool wide;

  const MarketShopCard({
    super.key,
    required this.shop,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final logo = ProfileCtrl.mediaUrl(shop.logo);
    final place = shop.address?.trim();
    final seller = shop.sellerProfile?.displayName.trim();
    final subtitle = (place != null && place.isNotEmpty)
        ? place
        : ((seller != null && seller.isNotEmpty) ? seller : 'Boutique Travex');
    final count = shop.productsCount;
    final countLabel =
        '$count publication${count > 1 ? 's' : ''}';

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colors.line),
          boxShadow: [
            BoxShadow(
              color: TravexColors.primaryDark.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: wide ? _wide(colors, logo, subtitle, countLabel) : _portrait(
          colors,
          logo,
          subtitle,
          countLabel,
        ),
      ),
    );
  }

  Widget _portrait(
    TravexScheme colors,
    String? logo,
    String subtitle,
    String countLabel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductNetworkImage(
                  url: logo,
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.storefront_rounded,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0x990B1220)],
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: _CountChip(label: countLabel),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shop.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TravexTypography.style(
                  fontWeight: FontWeight.w800,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TravexTypography.style(
                  fontSize: 12,
                  color: colors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _wide(
    TravexScheme colors,
    String? logo,
    String subtitle,
    String countLabel,
  ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 84,
              height: 84,
              child: ProductNetworkImage(
                url: logo,
                fit: BoxFit.cover,
                fallbackIcon: Icons.storefront_rounded,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TravexTypography.style(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TravexTypography.style(
                    fontSize: 13,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                _CountChip(label: countLabel, dark: false),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.muted),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final bool dark;

  const _CountChip({required this.label, this.dark = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dark
            ? TravexColors.white.withValues(alpha: 0.92)
            : const Color(0xFFE7F6F4),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TravexTypography.style(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: TravexColors.primaryDark,
        ),
      ),
    );
  }
}
