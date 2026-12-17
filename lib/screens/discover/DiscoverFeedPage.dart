import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/data/demo_listings.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/discover/feed_listing_slide.dart';

/// Feed vertical immersif — swipe comme TikTok, commerce comme Travex.
class DiscoverFeedPage extends StatefulWidget {
  const DiscoverFeedPage({super.key});

  @override
  State<DiscoverFeedPage> createState() => _DiscoverFeedPageState();
}

class _DiscoverFeedPageState extends State<DiscoverFeedPage> {
  final _pageController = PageController();
  final Set<String> _liked = {};
  int _index = 0;

  List<TravexListing> get _listings => demoListings;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openDetail(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarListingsFor(listing),
      ),
    );
  }

  void _toast(String msg, {AppToastKind kind = AppToastKind.success}) {
    AppToast.show(context, message: msg, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: TravexColors.primaryDark,
      ),
      child: Scaffold(
        backgroundColor: TravexColors.primaryDark,
        body: Stack(
          children: [
            PageView.builder(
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
                  listing: listing,
                  isActive: i == _index,
                  liked: _liked.contains(listing.id),
                  onOpenDetail: () => _openDetail(listing),
                  onBuy: () {
                    _toast('Ajouté au panier — ${listing.title}');
                    _openDetail(listing);
                  },
                  onMessage: () =>
                      Navigator.of(context).pushNamed(Routes.chatConversationsRoute),
                  onShare: () => _toast('Lien de partage prêt'),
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
                      icon: Icons.search_rounded,
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.searchRoute),
                    ),
                    const SizedBox(width: 8),
                    _TopChip(
                      icon: Icons.shopping_bag_outlined,
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.cartRoute),
                    ),
                  ],
                ),
              ),
            ),
            // Hint premier swipe
            if (_index == 0)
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

  const _TopChip({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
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
    );
  }
}
