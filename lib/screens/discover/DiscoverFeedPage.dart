import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CartCtrl.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/share_listing.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/discover/feed_listing_slide.dart';
import 'package:travex/widgets/discover/feed_shimmer.dart';

/// Feed vertical immersif — swipe comme TikTok, commerce comme Travex.
class DiscoverFeedPage extends StatefulWidget {
  const DiscoverFeedPage({super.key});

  @override
  State<DiscoverFeedPage> createState() => DiscoverFeedPageState();
}

class DiscoverFeedPageState extends State<DiscoverFeedPage> {
  final _pageController = PageController();
  final _catalog = CatalogBrowseCtrl();
  final Set<String> _liked = {};
  List<TravexListing> _listings = const [];
  int _index = 0;
  int _feedVersion = 0;
  bool _loading = true;
  String? _error;
  int _cartCount = 0;
  int _loadGen = 0;

  @override
  void initState() {
    super.initState();
    CartCtrl.count.addListener(_onCartCount);
    _cartCount = CartCtrl.count.value;
    _load();
    CartCtrl().show();
  }

  void _onCartCount() {
    if (!mounted) return;
    setState(() => _cartCount = CartCtrl.count.value);
  }

  Future<void> refreshFromTab() async {
    if (_pageController.hasClients && _index != 0) {
      await _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
    await _load(fromRefresh: true);
  }

  Future<void> _load({bool fromRefresh = false}) async {
    final gen = ++_loadGen;
    final previousIds = [for (final item in _listings) item.id];
    if (_listings.isEmpty) {
      final cached = await _catalog.products();
      if (!mounted || gen != _loadGen) return;
      if (cached.data != null && cached.data!.isNotEmpty) {
        setState(() {
          _loading = false;
          _listings = cached.data!;
          _error = null;
        });
      } else if (mounted) {
        setState(() => _loading = true);
      }
    }
    final result = await _catalog.products(
      refresh: true,
      allowCache: false,
    );
    if (!mounted || gen != _loadGen) return;
    if (!result.success || result.data == null) {
      setState(() {
        _loading = false;
        if (_listings.isEmpty) _error = result.message;
      });
      if (fromRefresh && _listings.isNotEmpty) {
        _toast(result.message, kind: AppToastKind.error);
      }
      return;
    }
    final next = result.data!;
    final nextIds = [for (final item in next) item.id];
    final hasNew = nextIds.any((id) => !previousIds.contains(id));
    final firstChanged =
        previousIds.isEmpty || nextIds.isEmpty || previousIds.first != nextIds.first;
    final resetFeed = fromRefresh ? (hasNew || firstChanged) : previousIds.isEmpty;
    final keepId = (!resetFeed && _index < _listings.length)
        ? _listings[_index].id
        : null;
    var nextIndex = 0;
    if (keepId != null) {
      final found = nextIds.indexOf(keepId);
      if (found >= 0) nextIndex = found;
    }
    setState(() {
      _loading = false;
      _listings = next;
      _error = null;
      _index = nextIndex;
      if (resetFeed) _feedVersion++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _listings.isEmpty || !_pageController.hasClients) return;
      _pageController.jumpToPage(_index);
    });
  }

  @override
  void dispose() {
    CartCtrl.count.removeListener(_onCartCount);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _addToCart(TravexListing listing) async {
    if (listing.variantCount > 0) {
      _openDetail(listing);
      return;
    }
    final id = int.tryParse(listing.id);
    if (id == null) return;
    final result = await CartCtrl().add(productId: id, quantity: 1);
    if (!mounted) return;
    if (!result.success) {
      _toast(result.message, kind: AppToastKind.error);
      if (result.message.contains('Connectez-vous')) {
        Navigator.of(context).pushNamed(Routes.loginRoute);
      }
      return;
    }
    await Navigator.of(context).pushNamed(Routes.cartRoute);
  }

  void _openDetail(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarCatalogListings(listing, _listings),
      ),
    );
  }

  void _toast(String msg, {AppToastKind kind = AppToastKind.success}) {
    AppToast.show(context, message: msg, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 58;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: TravexColors.primaryDark,
        body: Stack(
          children: [
            if (_loading && _listings.isEmpty)
              const FeedShimmer()
            else if (_listings.isEmpty)
              TravexPullRefresh(
                dark: true,
                top: top,
                onRefresh: () => _load(fromRefresh: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.38),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _error ?? 'Aucune publication pour le moment.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: TravexColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              TravexPullRefresh(
                dark: true,
                top: top,
                threshold: 36,
                enabled: _index == 0,
                onRefresh: () => _load(fromRefresh: true),
                child:                   PageView.builder(
                  key: ValueKey(_feedVersion),
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  physics: const BouncingScrollPhysics(
                    parent: PageScrollPhysics(),
                  ),
                  itemCount: _listings.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final listing = _listings[i];
                    return FeedListingSlide(
                      key: ValueKey('${listing.id}-$_feedVersion'),
                      listing: listing,
                      isActive: i == _index,
                      liked: _liked.contains(listing.id),
                      onOpenDetail: () => _openDetail(listing),
                      onBuy: () => _addToCart(listing),
                      onMessage: () => Navigator.of(context)
                          .pushNamed(Routes.chatConversationsRoute),
                      onShare: () => shareListing(listing),
                      onFavoriteChanged: (liked) {
                        setState(() {
                          if (liked) {
                            _liked.add(listing.id);
                          } else {
                            _liked.remove(listing.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    const Text(
                      'Pour vous',
                      style: TextStyle(
                        color: TravexColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    _TopChip(
                      icon: Icons.storefront_outlined,
                      onTap: () => Navigator.of(context)
                          .pushNamed(Routes.catalogShopsRoute),
                    ),
                    const SizedBox(width: 8),
                    _TopChip(
                      icon: Icons.search_rounded,
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.searchRoute),
                    ),
                    const SizedBox(width: 8),
                    _TopChip(
                      icon: Icons.shopping_bag_outlined,
                      badge: _cartCount > 0 ? '$_cartCount' : null,
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.cartRoute),
                    ),
                  ],
                ),
              ),
            ),
            if (!_loading && _listings.isNotEmpty && _index == 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + 210,
                child: IgnorePointer(
                  child: Column(
                    children: [
                      Icon(
                        Icons.keyboard_arrow_up_rounded,
                        color: TravexColors.white.withValues(alpha: 0.7),
                        size: 28,
                      ),
                      Text(
                        'Glissez pour la suite',
                        style: TextStyle(
                          color: TravexColors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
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

class _TopChip extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;

  const _TopChip({required this.icon, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: TravexColors.primaryDark.withValues(alpha: 0.35),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(icon, color: TravexColors.white, size: 20),
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: TravexColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: TravexColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
