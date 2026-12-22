import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/controllers/CartCtrl.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/data/demo_listings.dart';
import 'package:travex/models/cart_item_model.dart';
import 'package:travex/models/cart_model.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/product_variant_model.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/share_listing.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/product/product_card.dart';
import 'package:travex/widgets/product/product_gallery.dart';
import 'package:travex/widgets/product/product_price.dart';
import 'package:travex/widgets/product/product_shared.dart';
import 'package:travex/widgets/product/product_rating.dart';
import 'package:travex/widgets/product/quantity_selector.dart';
import 'package:travex/widgets/product/seller_card.dart';
import 'package:travex/widgets/product/variant_quantity_list.dart';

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
  bool _liked = false;
  bool _descOpen = false;
  bool _adding = false;
  TravexListing? _publicListing;
  ProductModel? _product;
  List<ProductVariantModel> _variants = const [];
  final Map<int, int> _variantQty = {};
  CartModel? _cart;

  TravexListing get listing => _publicListing ?? widget.listing;
  List<ProductVariantModel> get _activeVariants =>
      _variants.where((item) => item.isActive).toList();

  String get _currencyName {
    final currency = _product?.currency;
    if (currency == null) return listing.currency;
    final name = currency.name.trim();
    final symbol = currency.symbol.trim();
    if (name.isEmpty) return symbol.isEmpty ? listing.currency : symbol;
    if (symbol.isEmpty || symbol == name) return name;
    return '$name ($symbol)';
  }

  num _variantPrice(ProductVariantModel variant) =>
      variant.chargedPrice(listing.price);

  int get _selectedCount {
    if (_activeVariants.isEmpty) return _qty;
    return _variantQty.values.fold(0, (sum, qty) => sum + qty);
  }

  num get _selectionTotal {
    if (_activeVariants.isEmpty) return listing.price * _qty;
    var total = 0.0;
    for (final variant in _activeVariants) {
      total += _variantPrice(variant) * (_variantQty[variant.id] ?? 0);
    }
    return total;
  }

  num get _headerPrice {
    if (_activeVariants.isEmpty) return listing.price;
    final prices = _activeVariants.map(_variantPrice).toList()..sort();
    return prices.first;
  }

  bool get _pricesDiffer {
    if (_activeVariants.length < 2) {
      return _activeVariants.any((item) => !item.usesProductPrice);
    }
    final prices = _activeVariants.map(_variantPrice).toSet();
    return prices.length > 1 ||
        _activeVariants.any((item) => _variantPrice(item) != listing.price);
  }

  List<CartItemModel> get _cartLines {
    final id = int.tryParse(listing.id);
    if (id == null || _cart == null) return const [];
    return _cart!.items.where((item) => item.productId == id).toList();
  }

  Map<int, int> get _inCart {
    final counts = <int, int>{};
    for (final item in _cartLines) {
      final variantId = item.variantId;
      if (variantId == null) continue;
      counts[variantId] = (counts[variantId] ?? 0) + item.quantity;
    }
    return counts;
  }

  @override
  void initState() {
    super.initState();
    _loadPublic();
    _loadCart();
  }

  Future<void> _loadPublic() async {
    final id = int.tryParse(widget.listing.id);
    if (id == null) return;
    final result = await CatalogBrowseCtrl().product(id);
    if (!mounted || !result.success || result.data == null) return;
    final product = result.data!;
    final active = product.variants.where((item) => item.isActive).toList();
    setState(() {
      _product = product;
      _publicListing = listingFromProduct(product);
      _variants = product.variants;
      _variantQty.removeWhere(
        (id, _) => active.every((item) => item.id != id),
      );
      if (active.length == 1 && (_variantQty[active.first.id] ?? 0) == 0) {
        _variantQty[active.first.id] = 1;
      }
    });
  }

  Future<void> _loadCart() async {
    if (!CartCtrl().isLoggedIn) return;
    final result = await CartCtrl().show();
    if (!mounted || !result.success) return;
    setState(() => _cart = result.cart);
  }

  Future<void> _addToCart() async {
    if (_adding) return;
    final id = int.tryParse(listing.id);
    if (id == null) return;
    final lines = <({int productId, int quantity, int? variantId})>[];
    if (_activeVariants.isEmpty) {
      lines.add((productId: id, quantity: _qty, variantId: null));
    } else {
      for (final variant in _activeVariants) {
        final quantity = _variantQty[variant.id] ?? 0;
        if (quantity > 0) {
          lines.add((
            productId: id,
            quantity: quantity,
            variantId: variant.id,
          ));
        }
      }
      if (lines.isEmpty) {
        _toast(
          'Indiquez une quantité pour au moins une variante.',
          kind: AppToastKind.warning,
        );
        return;
      }
    }
    setState(() => _adding = true);
    final result = await CartCtrl().addLines(lines);
    if (!mounted) return;
    setState(() {
      _adding = false;
      if (result.success) {
        _cart = result.cart;
        if (_activeVariants.length == 1) {
          _variantQty[_activeVariants.first.id] = 1;
        } else {
          _variantQty.clear();
        }
        _qty = 1;
      }
    });
    if (!result.success) {
      _toast(result.message, kind: AppToastKind.error);
      if (result.message.contains('Connectez-vous')) {
        Navigator.of(context).pushNamed(Routes.loginRoute);
      }
      return;
    }
    await _showAddedSheet(lines.length);
  }

  Future<void> _showAddedSheet(int lineCount) async {
    final colors = TravexScheme.of(context);
    final another = _activeVariants.length > 1;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.card,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final bottom = MediaQuery.viewPaddingOf(context).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Ajouté au panier',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                another
                    ? 'Vous pouvez encore ajouter une autre variante de cet article.'
                    : lineCount > 1
                        ? 'Les variantes choisies sont dans le panier, chacune avec son prix.'
                        : 'Le prix et la devise ont été calculés pour vous.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await Navigator.of(this.context).pushNamed(Routes.cartRoute);
                    if (mounted) _loadCart();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: TravexColors.primary,
                    foregroundColor: TravexColors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Voir le panier'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(another ? 'Ajouter une autre variante' : 'Continuer'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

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
    await Future.wait([_loadPublic(), _loadCart()]);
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
                                onTap: () => shareListing(listing),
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
                          price: _headerPrice,
                          compareAtPrice: listing.compareAtPrice,
                          currency: listing.currency,
                          size: ProductPriceSize.large,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _activeVariants.isEmpty
                              ? 'Prix de l’article · $_currencyName'
                              : _pricesDiffer
                                  ? 'À partir de ce prix · prix de l’article ${formatTravexMoney(listing.price, currency: listing.currency)}'
                                  : 'Prix de l’article · $_currencyName',
                          style: TextStyle(
                            color: colors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        if (_activeVariants.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Toutes les variantes sont vendues en $_currencyName.',
                            style: TextStyle(
                              color: colors.muted,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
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
                        if (listing.displayCity.isNotEmpty) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.place_outlined,
                                size: 16,
                                color: TravexColors.primaryDark,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Ville : ${listing.displayCity}',
                                  style: TextStyle(
                                    color: colors.text,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        Text(
                          listing.description.trim().isEmpty
                              ? 'Aucune description pour cet article.'
                              : listing.description,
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
                        if (_activeVariants.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          VariantQuantityList(
                            variants: _activeVariants,
                            quantities: _variantQty,
                            inCart: _inCart,
                            productPrice: listing.price,
                            currency: listing.currency,
                            onChanged: (variantId, quantity) => setState(
                              () => _variantQty[variantId] = quantity,
                            ),
                          ),
                        ] else ...[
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
                                min: 1,
                                max: 999,
                                onChanged: (v) => setState(() => _qty = v),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            _selectedCount == 0
                                ? 'Choisissez une quantité'
                                : 'Sous-total ${formatTravexMoney(_selectionTotal, currency: listing.currency)} · $_selectedCount article${_selectedCount > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: colors.text,
                            ),
                          ),
                        ),
                        if (_cartLines.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _InCartBox(
                            lines: _cartLines,
                            currency: listing.currency,
                            onOpenCart: () async {
                              await Navigator.of(context)
                                  .pushNamed(Routes.cartRoute);
                              if (mounted) _loadCart();
                            },
                          ),
                        ],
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
                        label: _adding ? 'Ajout…' : 'Ajouter',
                        onTap: _adding ? () {} : _addToCart,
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

class _InCartBox extends StatelessWidget {
  final List<CartItemModel> lines;
  final String currency;
  final VoidCallback onOpenCart;

  const _InCartBox({
    required this.lines,
    required this.currency,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Déjà dans votre panier',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: colors.text,
                  ),
                ),
              ),
              TextButton(
                onPressed: onOpenCart,
                child: const Text('Voir'),
              ),
            ],
          ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${line.variantName ?? 'Article'} · ${line.quantity} · ${formatTravexMoney(line.unitPrice, currency: currency)}',
                style: TextStyle(
                  color: colors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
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
  final pull = refreshTriggerPullDistance <= 0
      ? 0.0
      : (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
  final busy = refreshState == RefreshIndicatorMode.refresh ||
      refreshState == RefreshIndicatorMode.armed;
  return SizedBox(
    height: pulledExtent,
    child: Center(
      child: TravexRefreshMark(
        progress: pull,
        refreshing: busy,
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
