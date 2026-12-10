import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_rating.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Carte boutique / store marketplace.
class StoreCard extends StatelessWidget {
  final String name;
  final String? logoUrl;
  final String? coverUrl;
  final String? location;
  final double? rating;
  final int? productCount;
  final bool verified;
  final bool following;
  final VoidCallback? onTap;
  final VoidCallback? onFollowTap;
  final int animationIndex;

  const StoreCard({
    super.key,
    required this.name,
    this.logoUrl,
    this.coverUrl,
    this.location,
    this.rating,
    this.productCount,
    this.verified = false,
    this.following = false,
    this.onTap,
    this.onFollowTap,
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: TravexColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: TravexColors.border.withValues(alpha: 0.75)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductNetworkImage(
                    url: coverUrl,
                    fallbackIcon: Icons.storefront_outlined,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x66000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 12,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: TravexColors.white, width: 2),
                            color: TravexColors.white,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ProductNetworkImage(
                            url: logoUrl,
                            fallbackIcon: Icons.store_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: TravexColors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                if (verified) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: TravexColors.primaryLight,
                                  ),
                                ],
                              ],
                            ),
                            if (location != null)
                              Text(
                                location!,
                                style: const TextStyle(
                                  color: Color(0xCCFFFFFF),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  if (rating != null)
                    ProductRating(rating: rating!, iconSize: 14, showValue: true),
                  if (productCount != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      '$productCount produits',
                      style: const TextStyle(
                        color: TravexColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (onFollowTap != null)
                    _FollowButton(following: following, onTap: onFollowTap!),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: (40 * animationIndex).ms)
        .fadeIn(duration: 300.ms)
        .moveY(begin: 10, end: 0, duration: 360.ms, curve: Curves.easeOutCubic);
  }
}

class _FollowButton extends StatelessWidget {
  final bool following;
  final VoidCallback onTap;

  const _FollowButton({required this.following, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: following ? TravexColors.surface : TravexColors.primaryDark,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              following ? 'Suivi' : 'Suivre',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                color: following ? TravexColors.textMain : TravexColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
