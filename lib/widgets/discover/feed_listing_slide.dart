import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_price.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Une annonce plein écran — geste vertical type TikTok, UI Travex.
class FeedListingSlide extends StatefulWidget {
  final TravexListing listing;
  final bool isActive;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onBuy;
  final VoidCallback? onMessage;
  final VoidCallback? onShare;
  final ValueChanged<bool>? onFavoriteChanged;
  final bool liked;

  const FeedListingSlide({
    super.key,
    required this.listing,
    this.isActive = false,
    this.onOpenDetail,
    this.onBuy,
    this.onMessage,
    this.onShare,
    this.onFavoriteChanged,
    this.liked = false,
  });

  @override
  State<FeedListingSlide> createState() => _FeedListingSlideState();
}

class _FeedListingSlideState extends State<FeedListingSlide> {
  late final PageController _imageController;
  int _imageIndex = 0;
  Timer? _autoplay;
  bool _holding = false;

  int get _imageCount {
    final count = widget.listing.imageUrls.length;
    return count == 0 ? 1 : count;
  }

  @override
  void initState() {
    super.initState();
    _imageController = PageController();
    _armAutoplay();
  }

  @override
  void didUpdateWidget(FeedListingSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.listing.id != oldWidget.listing.id ||
        widget.listing.imageUrls.length != oldWidget.listing.imageUrls.length) {
      _imageIndex = 0;
      if (_imageController.hasClients) _imageController.jumpToPage(0);
    }
    if (widget.isActive != oldWidget.isActive ||
        widget.listing.imageUrls.length != oldWidget.listing.imageUrls.length) {
      _armAutoplay();
    }
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    _imageController.dispose();
    super.dispose();
  }

  void _armAutoplay() {
    _autoplay?.cancel();
    if (!widget.isActive || _holding || _imageCount < 2) return;
    _autoplay = Timer(const Duration(seconds: 6), _advance);
  }

  void _advance() {
    if (!mounted || !widget.isActive || _holding || !_imageController.hasClients) {
      _armAutoplay();
      return;
    }
    final next = (_imageIndex + 1) % _imageCount;
    _imageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _hold(bool value) {
    _holding = value;
    if (value) {
      _autoplay?.cancel();
    } else {
      _armAutoplay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final images = listing.imageUrls.isEmpty ? <String?>[null] : listing.imageUrls;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Images — swipe horizontal, puis défilement automatique
        Listener(
          onPointerDown: (_) => _hold(true),
          onPointerUp: (_) => _hold(false),
          onPointerCancel: (_) => _hold(false),
          child: PageView.builder(
            controller: _imageController,
            itemCount: images.length,
            onPageChanged: (i) {
              setState(() => _imageIndex = i);
              _armAutoplay();
            },
            itemBuilder: (context, i) {
              return GestureDetector(
                onTap: widget.onOpenDetail,
                onDoubleTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onFavoriteChanged?.call(true);
                },
                child: Hero(
                  tag: listing.heroTag,
                  child: ProductNetworkImage(
                    url: images[i],
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.shopping_bag_outlined,
                  ),
                ),
              );
            },
          ),
        ),

        // Overlay haut / bas
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Colors.transparent,
                  Colors.transparent,
                  Color(0xCC0B1220),
                ],
                stops: [0, 0.22, 0.55, 1],
              ),
            ),
          ),
        ),

        // Indicateur images
        if (images.length > 1)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 56,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (i) {
                final active = i == _imageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? TravexColors.primary
                        : TravexColors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
          ),

        // Actions droite
        Positioned(
          right: 12,
          bottom: 120 + bottomPad,
          child: Column(
            children: [
              _SideAction(
                icon: widget.liked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: 'J’aime',
                color: widget.liked ? TravexColors.error : TravexColors.white,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onFavoriteChanged?.call(!widget.liked);
                },
              ),
              const SizedBox(height: 18),
              _SideAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Discuter',
                onTap: widget.onMessage,
              ),
              const SizedBox(height: 18),
              _SideAction(
                icon: Icons.ios_share_rounded,
                label: 'Partager',
                onTap: widget.onShare,
              ),
              const SizedBox(height: 18),
              _SideAction(
                icon: Icons.open_in_full_rounded,
                label: 'Détail',
                onTap: widget.onOpenDetail,
              ),
            ],
          ),
        ),

        // Infos bas
        Positioned(
          left: 16,
          right: 88,
          bottom: 24 + bottomPad,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: listing.sellerAvatar == null
                          ? CircleAvatar(
                              radius: 16,
                              backgroundColor: TravexColors.primary,
                              child: Text(
                                listing.sellerName.isNotEmpty
                                    ? listing.sellerName[0].toUpperCase()
                                    : 'T',
                                style: const TextStyle(
                                  color: TravexColors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            )
                          : ProductNetworkImage(
                              url: listing.sellerAvatar,
                              width: 32,
                              height: 32,
                              fallbackIcon: Icons.storefront_rounded,
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      listing.sellerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: TravexColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (listing.sellerVerified) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: TravexColors.primaryLight,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text(
                listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: TravexColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${listing.location} · ${listing.category}',
                style: TextStyle(
                  color: TravexColors.white.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ProductPrice(
                    price: listing.price,
                    compareAtPrice: listing.compareAtPrice,
                    currency: listing.currency,
                    size: ProductPriceSize.medium,
                    priceColor: TravexColors.white,
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: widget.onBuy,
                      style: FilledButton.styleFrom(
                        backgroundColor: TravexColors.primary,
                        foregroundColor: TravexColors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        widget.listing.variantCount > 0 ? 'Choisir' : 'Panier',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onOpenDetail,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: TravexColors.white,
                        side: BorderSide(
                          color: TravexColors.white.withValues(alpha: 0.45),
                        ),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Voir plus'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SideAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _SideAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = TravexColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: TravexColors.primaryDark.withValues(alpha: 0.35),
              shape: BoxShape.circle,
              border: Border.all(
                color: TravexColors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: TravexColors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
