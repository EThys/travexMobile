import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_price.dart';
import 'package:travex/widgets/product/product_rating.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum ProductCardLayout { grid, list, compact }

/// Carte produit e-commerce premium — grille, liste ou compact.
class ProductCard extends StatelessWidget {
  final String title;
  final num price;
  final num? compareAtPrice;
  final String? imageUrl;
  final String currency;
  final double? rating;
  final int? reviewCount;
  final bool isFavorite;
  final bool isNew;
  final String? badgeLabel;
  final String? subtitle;
  final ProductCardLayout layout;
  final String? heroTag;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onFavoriteChanged;
  final int animationIndex;

  const ProductCard({
    super.key,
    required this.title,
    required this.price,
    this.compareAtPrice,
    this.imageUrl,
    this.currency = 'USD',
    this.rating,
    this.reviewCount,
    this.isFavorite = false,
    this.isNew = false,
    this.badgeLabel,
    this.subtitle,
    this.layout = ProductCardLayout.grid,
    this.heroTag,
    this.onTap,
    this.onFavoriteChanged,
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final card = switch (layout) {
      ProductCardLayout.list => _ListBody(data: this),
      ProductCardLayout.compact => _CompactBody(data: this),
      ProductCardLayout.grid => _GridBody(data: this),
    };

    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: card,
    )
        .animate(delay: (40 * animationIndex).ms)
        .fadeIn(duration: 320.ms, curve: Curves.easeOut)
        .moveY(begin: 12, end: 0, duration: 380.ms, curve: Curves.easeOutCubic);
  }
}

class _GridBody extends StatelessWidget {
  final ProductCard data;
  const _GridBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final title = displayListingTitle(data.title);
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: data.heroTag ?? 'product-${data.title}-$hashCode',
                  child: ProductNetworkImage(
                    url: data.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      if (data.badgeLabel != null)
                        ProductBadge.sale(data.badgeLabel!),
                      if (data.isNew) ProductBadge.fresh('Nouveau'),
                    ],
                  ),
                ),
                if (data.onFavoriteChanged != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FavoriteButton(
                      liked: data.isFavorite,
                      onChanged: data.onFavoriteChanged,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    height: 1.25,
                    color: colors.text,
                  ),
                ),
                if (data.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    data.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: TravexColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                ProductPrice(
                  price: data.price,
                  compareAtPrice: data.compareAtPrice,
                  currency: data.currency,
                  size: ProductPriceSize.compact,
                ),
                if (data.rating != null) ...[
                  const SizedBox(height: 6),
                  ProductRating(
                    rating: data.rating!,
                    reviewCount: data.reviewCount,
                    iconSize: 13,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListBody extends StatelessWidget {
  final ProductCard data;
  const _ListBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Container(
      height: 118,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductNetworkImage(url: data.imageUrl),
                if (data.isNew)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: ProductBadge.fresh('Nouveau'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayListingTitle(data.title),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: colors.text,
                    ),
                  ),
                  const Spacer(),
                  ProductPrice(
                    price: data.price,
                    compareAtPrice: data.compareAtPrice,
                    currency: data.currency,
                    size: ProductPriceSize.medium,
                  ),
                  if (data.rating != null) ...[
                    const SizedBox(height: 4),
                    ProductRating(
                      rating: data.rating!,
                      reviewCount: data.reviewCount,
                      iconSize: 13,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (data.onFavoriteChanged != null)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: FavoriteButton(
                liked: data.isFavorite,
                onChanged: data.onFavoriteChanged,
              ),
            ),
        ],
      ),
    );
  }
}

class _CompactBody extends StatelessWidget {
  final ProductCard data;
  const _CompactBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return SizedBox(
      width: 148,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.85,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductNetworkImage(
                  url: data.imageUrl,
                  borderRadius: BorderRadius.circular(18),
                ),
                if (data.onFavoriteChanged != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FavoriteButton(
                      liked: data.isFavorite,
                      size: 32,
                      onChanged: data.onFavoriteChanged,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            displayListingTitle(data.title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              height: 1.25,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 4),
          ProductPrice(
            price: data.price,
            compareAtPrice: data.compareAtPrice,
            currency: data.currency,
            size: ProductPriceSize.compact,
          ),
        ],
      ),
    );
  }
}
