import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/data/demo_listings.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/product/product_card.dart';
import 'package:travex/widgets/product/product_gallery.dart';
import 'package:travex/widgets/product/product_price.dart';
import 'package:travex/widgets/product/product_rating.dart';
import 'package:travex/widgets/product/quantity_selector.dart';
import 'package:travex/widgets/product/seller_card.dart';
import 'package:travex/widgets/product/variant_selector.dart';

class ProductDetailPage extends StatefulWidget {
  final TravexListing listing;
  final List<TravexListing>? similar;

  const ProductDetailPage({
    super.key,
    required this.listing,
    this.similar,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _qty = 1;
  String? _sizeId = 'm';
  bool _liked = false;
  bool _descOpen = false;

  TravexListing get listing => widget.listing;

  List<TravexListing> get similar =>
      widget.similar ?? similarListingsFor(listing);

  void _openSimilar(TravexListing item) {
    Navigator.of(context).pushReplacementNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: item,
        similar: similarListingsFor(item),
      ),
    );
  }

  void _toast(String msg, {AppToastKind kind = AppToastKind.info}) {
    AppToast.show(context, message: msg, kind: kind);
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final colors = TravexScheme.of(context);
    final longDescription = listing.description.trim().length > 110;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: Stack(
          children: [
            CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: _refresh,
                  builder: _refreshBuilder,
                ),
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      ProductGallery(
                        imageUrls: listing.imageUrls,
                        height: MediaQuery.sizeOf(context).height * 0.48,
                        heroTag: listing.heroTag,
                        overlays: [
                          if (listing.isNew || listing.compareAtPrice != null)
                            Positioned(
                              left: 16,
                              bottom: 20,
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  if (listing.isNew)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: TravexColors.primaryDark,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Nouveau',
                                        style: TextStyle(
                                          color: TravexColors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  if (listing.shipsInternational)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: TravexColors.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'International',
                                        style: TextStyle(
                                          color: TravexColors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: Row(
                            children: [
                              _RoundBtn(
                                icon: Icons.arrow_back_rounded,
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                              const Spacer(),
                              _RoundBtn(
                                icon: _liked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                iconColor:
                                    _liked ? TravexColors.error : null,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  setState(() => _liked = !_liked);
                                },
                              ),
                              const SizedBox(width: 8),
                              _RoundBtn(
                                icon: Icons.ios_share_rounded,
                                onTap: () => _toast('Partage bientôt prêt'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.category.toUpperCase(),
                          style: const TextStyle(
                            color: TravexColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          listing.displayTitle,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            height: 1.15,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: TravexColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                listing.location,
                                style: const TextStyle(
                                  color: TravexColors.textMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ProductPrice(
                          price: listing.price,
                          compareAtPrice: listing.compareAtPrice,
                          currency: listing.currency,
                          size: ProductPriceSize.large,
                        ),
                        const SizedBox(height: 10),
                        ProductRating(
                          rating: listing.rating,
                          reviewCount: listing.reviewCount,
                          iconSize: 18,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Description',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          listing.description,
                          maxLines: longDescription && !_descOpen ? 3 : null,
                          overflow: longDescription && !_descOpen
                              ? TextOverflow.ellipsis
                              : TextOverflow.visible,
                          style: TextStyle(
                            color: colors.muted,
                            height: 1.5,
                            fontSize: 14.5,
                          ),
                        ),
                        if (longDescription)
                          GestureDetector(
                            onTap: () => setState(() => _descOpen = !_descOpen),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _descOpen ? 'Fermer' : 'Ouvrir',
                                style: const TextStyle(
                                  color: TravexColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 22),
                        VariantSelector(
                          title: 'Taille',
                          selectedId: _sizeId,
                          selectedLabelPrefix: '',
                          options: const [
                            ProductVariantOption(id: 's', label: 'S'),
                            ProductVariantOption(id: 'm', label: 'M'),
                            ProductVariantOption(id: 'l', label: 'L'),
                            ProductVariantOption(id: 'xl', label: 'XL'),
                            ProductVariantOption(
                              id: 'xxl',
                              label: 'XXL',
                              available: false,
                            ),
                          ],
                          onSelected: (o) => setState(() => _sizeId = o.id),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Text(
                              'Quantité',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: colors.text,
                              ),
                            ),
                            const Spacer(),
                            QuantitySelector(
                              value: _qty,
                              onChanged: (v) => setState(() => _qty = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SellerCard(
                          name: listing.sellerName,
                          avatarUrl: listing.sellerAvatar,
                          subtitle: '${listing.location} · Boutique Travex',
                          rating: listing.rating,
                          salesCount: listing.sellerSales,
                          verified: listing.sellerVerified,
                          online: true,
                          onMessage: () => Navigator.of(context)
                              .pushNamed(Routes.chatConversationsRoute),
                          onViewShop: () => _toast('Boutique du vendeur'),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Offres similaires',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 320.ms).moveY(begin: 10, end: 0),
                  ),
                ),
                SliverToBoxAdapter(
                  child: similar.isEmpty
                      ? const SizedBox(height: 120)
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 120),
                          child: _AutoSimilarStrip(
                            items: similar,
                            onTap: _openSimilar,
                          ),
                        ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottom),
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: 0.96),
                  border: Border(
                    top: BorderSide(color: colors.line),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _DetailAction(
                        icon: Icons.shopping_bag_outlined,
                        label: 'Panier',
                        onTap: () => _toast('Ajouté au panier (x$_qty)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailAction(
                        icon: Icons.payments_outlined,
                        label: 'Payer',
                        filled: true,
                        onTap: () => Navigator.of(context)
                            .pushNamed(Routes.checkoutRoute),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoSimilarStrip extends StatefulWidget {
  final List<TravexListing> items;
  final ValueChanged<TravexListing> onTap;

  const _AutoSimilarStrip({required this.items, required this.onTap});

  @override
  State<_AutoSimilarStrip> createState() => _AutoSimilarStripState();
}

class _AutoSimilarStripState extends State<_AutoSimilarStrip> {
  final _controller = ScrollController();
  Timer? _timer;
  bool _paused = false;

  static const _cardWidth = 168.0;
  static const _gap = 12.0;

  double get _step => _cardWidth + _gap;

  double get _loopWidth => widget.items.length * _step;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 32), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _tick() {
    if (_paused || !mounted || !_controller.hasClients || widget.items.length < 2) {
      return;
    }
    final loop = _loopWidth;
    if (loop <= 0) return;
    var next = _controller.offset + 0.7;
    if (next >= loop) next -= loop;
    _controller.jumpTo(next);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final copies = items.length < 2 ? items.length : items.length * 3;

    return SizedBox(
      height: 332,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification &&
              notification.dragDetails != null) {
            _paused = true;
          } else if (notification is ScrollEndNotification && _paused) {
            Future<void>.delayed(const Duration(seconds: 2), () {
              if (mounted) _paused = false;
            });
          }
          return false;
        },
        child: ListView.separated(
          controller: _controller,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: copies,
          separatorBuilder: (_, __) => const SizedBox(width: _gap),
          itemBuilder: (context, i) {
            final item = items[i % items.length];
            return SizedBox(
              width: _cardWidth,
              child: ProductCard(
                title: item.title,
                price: item.price,
                compareAtPrice: item.compareAtPrice,
                imageUrl: item.coverUrl,
                currency: item.currency,
                rating: item.rating,
                reviewCount: item.reviewCount,
                isNew: item.isNew,
                subtitle: item.location,
                layout: ProductCardLayout.grid,
                animationIndex: 0,
                heroTag: 'similar-${item.id}-$i',
                onTap: () => widget.onTap(item),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _DetailAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final ink = filled ? TravexColors.white : colors.text;
    final fill = filled ? TravexColors.primary : colors.canvas;
    return Material(
      color: fill,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: filled
            ? BorderSide.none
            : BorderSide(color: colors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: ink, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _refreshBuilder(
  BuildContext context,
  RefreshIndicatorMode refreshState,
  double pulledExtent,
  double refreshTriggerPullDistance,
  double refreshIndicatorExtent,
) {
  final colors = TravexScheme.of(context);
  final pull = refreshTriggerPullDistance <= 0
      ? 0.0
      : (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
  final busy = refreshState == RefreshIndicatorMode.refresh ||
      refreshState == RefreshIndicatorMode.armed;
  return SizedBox(
    height: pulledExtent,
    child: Center(
      child: Opacity(
        opacity: pull,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.card,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: TravexColors.primary,
                  ),
                )
              : Transform.rotate(
                  angle: pull * 5.2,
                  child: Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: TravexColors.primary
                        .withValues(alpha: 0.35 + pull * 0.65),
                  ),
                ),
        ),
      ),
    ),
  );
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _RoundBtn({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TravexColors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: iconColor ?? TravexColors.textMain, size: 20),
        ),
      ),
    );
  }
}
