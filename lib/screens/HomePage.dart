import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:travex/data/demo_listings.dart';
import 'package:travex/data/home_categories.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_search_field.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/app_skeleton.dart';
import 'package:travex/widgets/product/product_card.dart';
import 'package:travex/widgets/product/product_shared.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Set<String> _liked = {};
  bool _loading = true;
  bool _onBrand = false;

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
    _loadMarket();
  }

  Future<void> _loadMarket() async {
    if (!_loading && mounted) setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (mounted) setState(() => _loading = false);
  }

  List<TravexListing> get _abroad =>
      demoListings.where((item) => item.isOutsideCongo).toList();

  List<TravexListing> get _local =>
      demoListings.where((item) => !item.isOutsideCongo).toList();

  void _open(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarListingsFor(listing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final popular = demoListings.take(6).toList();

    final colors = TravexScheme.of(context);

    final overlay = _onBrand
        ? SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent)
        : (Theme.of(context).brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent);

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
                    cartCount: 2,
                    onCart: () =>
                        Navigator.of(context).pushNamed(Routes.cartRoute),
                    onNotify: () => Navigator.of(context)
                        .pushNamed(Routes.notificationPageRoute),
                  ),
                  const SizedBox(height: 12),
                  AppSearchField(
                    onBrand: _onBrand,
                    hint: 'Rechercher un produit, une marque…',
                    showFilter: true,
                    onFilterTap: () => AppToast.show(
                      context,
                      message: 'Filtres — bientôt',
                    ),
                    onSubmitted: (_) =>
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
                  if (demoListings.isNotEmpty) _open(demoListings.first);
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
                  itemCount: homeCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final cat = homeCategories[i];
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
              const SizedBox(height: 22),
              _SectionHeader(
                title: 'Picks populaires',
                action: 'Voir tout',
                onAction: () {},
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
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Text('Rien dans cette catégorie pour le moment.'),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
                      color: TravexColors.primary.withValues(alpha: 0.35 + pull * 0.65),
                    ),
                  ),
          ),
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
            Icon(category.icon, size: 22, color: TravexColors.primary),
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
