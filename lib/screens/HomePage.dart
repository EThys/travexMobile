import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:travex/controllers/CartCtrl.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/data/home_categories.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_search_field.dart';
import 'package:travex/widgets/app/app_skeleton.dart';
import 'package:travex/widgets/app/travex_dock_inset.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/market/market_shop_card.dart';
import 'package:travex/widgets/product/product_card.dart';
import 'package:travex/widgets/product/product_shared.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _catalog = CatalogBrowseCtrl();
  final Set<String> _liked = {};
  List<TravexListing> _listings = const [];
  List<ShopModel> _shops = const [];
  List<HomeCategory> _categories = homeCategories;
  bool _loading = true;
  bool _onBrand = false;
  int _cartCount = 0;
  String? _error;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical || notification.depth != 0) {
      return false;
    }
    final next = notification.metrics.pixels > 24;
    if (next != _onBrand) setState(() => _onBrand = next);
    return false;
  }

  @override
  void initState() {
    super.initState();
    CartCtrl.count.addListener(_onCartCount);
    _cartCount = CartCtrl.count.value;
    _loadMarket();
    CartCtrl().show();
  }

  void _onCartCount() {
    if (!mounted) return;
    setState(() => _cartCount = CartCtrl.count.value);
  }

  @override
  void dispose() {
    CartCtrl.count.removeListener(_onCartCount);
    super.dispose();
  }

  Future<void> _loadMarket() async {
    if (_listings.isEmpty && _shops.isEmpty) {
      final cachedProducts = await _catalog.products();
      final cachedShops = await _catalog.shops();
      if (mounted &&
          ((cachedProducts.data?.isNotEmpty ?? false) ||
              (cachedShops.data?.isNotEmpty ?? false))) {
        setState(() {
          _loading = false;
          _listings = cachedProducts.data ?? _listings;
          _shops = cachedShops.data ?? _shops;
        });
      } else if (!_loading && mounted) {
        setState(() => _loading = true);
      }
    }
    final products = await _catalog.products(refresh: true);
    final shops = await _catalog.shops(refresh: true);
    final categories = await _catalog.categories();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (products.data != null && products.data!.isNotEmpty) {
        _listings = products.data!;
      } else if (products.success) {
        _listings = products.data ?? const [];
      }
      if (shops.data != null && shops.data!.isNotEmpty) {
        _shops = shops.data!;
      } else if (shops.success) {
        _shops = shops.data ?? const [];
      }
      if (categories.data != null && categories.data!.isNotEmpty) {
        _categories = [
          homeCategories.first,
          for (final category in categories.data!)
            HomeCategory(
              id: '${category.id}',
              label: category.name,
              icon: iconForCategoryName(category.name),
            ),
        ];
      }
      _error = products.success ? null : products.message;
    });
  }

  List<TravexListing> get _abroad =>
      _listings.where((item) => item.isOutsideCongo).toList();

  List<TravexListing> get _local =>
      _listings.where((item) => !item.isOutsideCongo).toList();

  void _open(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarCatalogListings(listing, _listings),
      ),
    );
  }

  void _openShop(ShopModel shop) {
    Navigator.of(context).pushNamed(
      Routes.catalogShopRoute,
      arguments: shop.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final popular = _listings.take(6).toList();

    final colors = TravexScheme.of(context);

    final overlay = (_onBrand
            ? SystemUiOverlayStyle.dark
            : (Theme.of(context).brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark))
        .copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
      backgroundColor: colors.canvas,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: _loadMarket,
              builder: _refreshBuilder,
            ),
            SliverAppBar(
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              shadowColor: Colors.transparent,
              toolbarHeight: 118,
              titleSpacing: 20,
              flexibleSpace: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                color: _onBrand ? TravexColors.primary : colors.canvas,
              ),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _HomeHeader(
                    onBrand: _onBrand,
                    cartCount: _cartCount,
                    onCart: () =>
                        Navigator.of(context).pushNamed(Routes.cartRoute),
                    onNotify: () => Navigator.of(context)
                        .pushNamed(Routes.notificationPageRoute),
                  ),
                  const SizedBox(height: 12),
                  AppSearchField(
                    onBrand: _onBrand,
                    hint: 'Rechercher un produit, une marque…',
                    readOnly: true,
                    showFilter: true,
                    onTap: () =>
                        Navigator.of(context).pushNamed(Routes.searchRoute),
                    onFilterTap: () =>
                        Navigator.of(context).pushNamed(Routes.searchRoute),
                  ),
                ],
              ),
            ),
            if (_loading)
              ..._skeletonSlivers()
            else
              ..._catalogSlivers(popular),
          ],
        ),
      ),
      ),
    );
  }

  List<Widget> _catalogSlivers(List<TravexListing> popular) {
    final abroad = _abroad;
    final local = _local;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroBanner(
                onShop: () {
                  if (_listings.isNotEmpty) {
                    _open(_listings.first);
                  } else {
                    Navigator.of(context).pushNamed(Routes.catalogShopsRoute);
                  }
                },
              ).animate().fadeIn(delay: 80.ms).scale(
                    begin: const Offset(0.98, 0.98),
                    end: const Offset(1, 1),
                  ),
              const SizedBox(height: 20),
              const _SectionHeader(title: 'Catégories'),
              const SizedBox(height: 12),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    return _CategoryChip(
                      category: cat,
                      onTap: () => Navigator.of(context).pushNamed(
                        Routes.categoryRoute,
                        arguments: cat,
                      ),
                    );
                  },
                ),
              ),
              if (_shops.isNotEmpty) ...[
                const SizedBox(height: 22),
                _SectionHeader(
                  title: 'Boutiques',
                  action: 'Voir tout',
                  onAction: () =>
                      Navigator.of(context).pushNamed(Routes.catalogShopsRoute),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 228,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _shops.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final shop = _shops[i];
                      return SizedBox(
                        width: 156,
                        child: MarketShopCard(
                          shop: shop,
                          onTap: () => _openShop(shop),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 22),
              _SectionHeader(
                title: 'Publications',
                action: 'Voir tout',
                onAction: () => Navigator.of(context).pushNamed(
                  Routes.categoryRoute,
                  arguments: homeCategories.first,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(child: _offerRow(popular, 'home-pop')),
      if (abroad.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: _SectionHeader(
              title: 'Pour vous hors du pays',
              action: 'Voir tout',
              onAction: () {},
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(child: _offerRow(abroad, 'home-away', showPlace: true)),
      ],
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            children: [
              const _TrustRow(),
              const SizedBox(height: 26),
              _SectionHeader(
                title: 'Pour vous à Kinshasa',
                action: 'Explorer',
                onAction: () {},
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      if (local.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              28 + travexDockScrollInset(context),
            ),
            child: Text(
              _error ?? 'Aucune publication pour le moment.',
            ),
          ),
        )
      else
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            28 + travexDockScrollInset(context),
          ),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final item = local[i];
                return ProductCard(
                  title: item.title,
                  price: item.price,
                  compareAtPrice: item.compareAtPrice,
                  imageUrl: item.coverUrl,
                  currency: item.currency,
                  rating: item.rating,
                  reviewCount: item.reviewCount,
                  isNew: item.isNew,
                  subtitle: item.location,
                  isFavorite: _liked.contains(item.id),
                  animationIndex: i,
                  heroTag: 'home-grid-${item.id}',
                  onTap: () => _open(item),
                  onFavoriteChanged: (v) => _toggleLike(item.id, v),
                );
              },
              childCount: local.length,
            ),
          ),
        ),
    ];
  }

  Widget _offerRow(
    List<TravexListing> items,
    String heroPrefix, {
    bool showPlace = false,
  }) {
    return SizedBox(
      height: 268,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final item = items[i];
          return SizedBox(
            width: 168,
            child: ProductCard(
              title: item.title,
              price: item.price,
              compareAtPrice: item.compareAtPrice,
              imageUrl: item.coverUrl,
              currency: item.currency,
              rating: item.rating,
              reviewCount: item.reviewCount,
              isNew: item.isNew,
              subtitle: showPlace ? item.location : null,
              isFavorite: _liked.contains(item.id),
              layout: ProductCardLayout.grid,
              animationIndex: i,
              heroTag: '$heroPrefix-${item.id}',
              onTap: () => _open(item),
              onFavoriteChanged: (v) => _toggleLike(item.id, v),
            ),
          );
        },
      ),
    );
  }

  void _toggleLike(String id, bool liked) {
    setState(() {
      if (liked) {
        _liked.add(id);
      } else {
        _liked.remove(id);
      }
    });
  }

  List<Widget> _skeletonSlivers() {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton.card(height: 148),
              const SizedBox(height: 16),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 6,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, __) => const AppSkeleton(
                    width: 78,
                    height: 96,
                    radius: 20,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AppSkeleton.line(width: 160, height: 16),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(child: _skeletonRow()),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: AppSkeleton.line(width: 200, height: 16),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 12)),
      SliverToBoxAdapter(child: _skeletonRow()),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
          child: AppSkeleton.line(width: 180, height: 16),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 12)),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          28 + travexDockScrollInset(context),
        ),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, __) => const AppProductCardSkeleton(),
            childCount: 4,
          ),
        ),
      ),
    ];
  }

  Widget _skeletonRow() {
    return SizedBox(
      height: 248,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => const SizedBox(
          width: 168,
          child: AppProductCardSkeleton(),
        ),
      ),
    );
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
}

class _HomeHeader extends StatelessWidget {
  final int cartCount;
  final VoidCallback onCart;
  final VoidCallback onNotify;
  final bool onBrand;

  const _HomeHeader({
    required this.cartCount,
    required this.onCart,
    required this.onNotify,
    required this.onBrand,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final ink = onBrand ? TravexColors.textMain : colors.text;
    final markBg = onBrand ? TravexColors.white : null;
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: markBg,
            gradient: onBrand ? null : TravexColors.gradientBrand,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            'T',
            style: TravexTypography.style(
              color: onBrand ? TravexColors.primary : TravexColors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          Constantes.appName,
          style: TravexTypography.style(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
            color: ink,
          ),
        ),
        const Spacer(),
        _HeaderIcon(
          icon: Iconsax.notification,
          onBrand: onBrand,
          onTap: onNotify,
        ),
        const SizedBox(width: 8),
        _HeaderIcon(
          icon: Iconsax.shopping_bag,
          onBrand: onBrand,
          badge: cartCount > 0 ? '$cartCount' : null,
          onTap: onCart,
        ),
      ],
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final String? badge;
  final VoidCallback onTap;
  final bool onBrand;

  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    required this.onBrand,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final ink = onBrand ? TravexColors.textMain : colors.text;
    final fill = onBrand ? TravexColors.white : colors.card;
    return Material(
      color: fill,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 22, color: ink),
                  if (badge != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 16),
                    height: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: TravexColors.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badge!,
                      style: TravexTypography.style(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: TravexColors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final HomeCategory category;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 78,
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(category.icon, size: 20, color: TravexColors.primary),
            const SizedBox(height: 8),
            Text(
              category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TravexTypography.style(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final VoidCallback onShop;

  const _HeroBanner({required this.onShop});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 188,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ProductNetworkImage(
              url:
                  'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=1200',
              fit: BoxFit.cover,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xE61E1B4B),
                    Color(0x662BB5A0),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    'Achetez. Vendez.\nPartout.',
                    style: TravexTypography.style(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: TravexColors.white,
                      height: 1.1,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: TravexColors.white,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: onShop,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Explorer',
                              style: TravexTypography.style(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: TravexColors.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Iconsax.arrow_right_3,
                              size: 16,
                              color: TravexColors.primaryDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final label = action;
    return Row(
      children: [
        Text(
          title,
          style: TravexTypography.style(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: TravexScheme.of(context).text,
          ),
        ),
        const Spacer(),
        if (label != null && label.isNotEmpty)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TravexTypography.style(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: TravexColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Iconsax.arrow_right_3,
                  size: 14,
                  color: TravexColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Iconsax.verify, 'Qualité vérifiée'),
      (Iconsax.truck_fast, 'Livraison rapide'),
      (Iconsax.refresh, 'Retours faciles'),
    ];

    final colors = TravexScheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: items.map((e) {
          return Expanded(
            child: Column(
              children: [
                Icon(e.$1, size: 22, color: TravexColors.primary),
                const SizedBox(height: 6),
                Text(
                  e.$2,
                  textAlign: TextAlign.center,
                  style: TravexTypography.style(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

