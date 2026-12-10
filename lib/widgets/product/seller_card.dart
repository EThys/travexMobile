import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_rating.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Carte vendeur — profil compact pour fiche produit / chat.
class SellerCard extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String? subtitle;
  final double? rating;
  final int? salesCount;
  final bool verified;
  final bool online;
  final VoidCallback? onTap;
  final VoidCallback? onMessage;
  final VoidCallback? onViewShop;
  final int animationIndex;

  const SellerCard({
    super.key,
    required this.name,
    this.avatarUrl,
    this.subtitle,
    this.rating,
    this.salesCount,
    this.verified = false,
    this.online = false,
    this.onTap,
    this.onMessage,
    this.onViewShop,
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TravexColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: TravexColors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ProductNetworkImage(
                        url: avatarUrl,
                        fallbackIcon: Icons.person_rounded,
                      ),
                    ),
                    if (online)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: TravexColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: TravexColors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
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
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: TravexColors.textMain,
                              ),
                            ),
                          ),
                          if (verified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: TravexColors.primary,
                            ),
                          ],
                        ],
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: TravexColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (rating != null)
                            ProductRating(
                              rating: rating!,
                              iconSize: 13,
                              showValue: true,
                            ),
                          if (salesCount != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '$salesCount ventes',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: TravexColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onMessage != null || onViewShop != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onViewShop != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onViewShop,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Boutique'),
                      ),
                    ),
                  if (onViewShop != null && onMessage != null)
                    const SizedBox(width: 10),
                  if (onMessage != null)
                    Expanded(
                      child: FilledButton(
                        onPressed: onMessage,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Message'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    )
        .animate(delay: (35 * animationIndex).ms)
        .fadeIn(duration: 280.ms)
        .moveY(begin: 8, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
  }
}
