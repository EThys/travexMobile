import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/data/marketplace_store.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/product/product_card.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Fiche Market d'une boutique et de ses publications.
class CatalogShopPage extends StatefulWidget {
  final int shopId;

  const CatalogShopPage({super.key, required this.shopId});

  @override
  State<CatalogShopPage> createState() => _CatalogShopPageState();
}

class _CatalogShopPageState extends State<CatalogShopPage> {
  final _catalog = CatalogBrowseCtrl();
  ShopModel? _shop;
  List<TravexListing> _products = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_shop == null) {
      final cachedShop = await MarketplaceStore.instance.shop(widget.shopId);
      final cachedProducts = await MarketplaceStore.instance.products(
        shopId: widget.shopId,
      );
      if (mounted && cachedShop != null) {
        setState(() {
          _shop = cachedShop;
          _products = cachedProducts.map(listingFromProduct).toList();
          _loading = false;
        });
      }
    }
    final result = await _catalog.shop(widget.shopId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.data != null) {
        _shop = result.data!.shop;
        _products = result.data!.products;
        _error = null;
      } else if (_shop == null) {
        _error = result.message;
      }
    });
  }

  void _open(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarCatalogListings(listing, _products),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final shop = _shop;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: _loading
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: FormShimmer(lines: 6),
              )
            : shop == null
                ? Center(
                    child: Text(
                      _error ?? 'Boutique introuvable.',
                      style: TravexTypography.style(color: colors.muted),
                    ),
                  )
                : TravexPullRefresh(
                    onRefresh: _load,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _hero(colors, shop)),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                            child: Text(
                              'Publications',
                              style: TravexTypography.style(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: colors.text,
                              ),
                            ),
                          ),
                        ),
                        if (_products.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Text(
                                'Aucune publication dans cette boutique.',
                                textAlign: TextAlign.center,
                                style: TravexTypography.style(color: colors.muted),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, i) {
                                  final item = _products[i];
                                  return ProductCard(
                                    title: item.title,
                                    price: item.price,
                                    imageUrl: item.coverUrl,
                                    currency: item.currency,
                                    isNew: item.isNew,
                                    subtitle: item.location,
                                    heroTag: 'shop-${shop.id}-${item.id}',
                                    onTap: () => _open(item),
                                  );
                                },
                                childCount: _products.length,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _hero(TravexScheme colors, ShopModel shop) {
    final logo = ProfileCtrl.mediaUrl(shop.logo);
    final seller = shop.sellerProfile?.displayName.trim();
    final count = _products.isNotEmpty ? _products.length : shop.productsCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: ProductNetworkImage(
                url: logo,
                fit: BoxFit.cover,
                fallbackIcon: Icons.storefront_rounded,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x66000000), Color(0xCC0B1220)],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: ProductNetworkImage(
                        url: logo,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.storefront_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.name,
                          style: TravexTypography.style(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: TravexColors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (seller != null && seller.isNotEmpty)
                          Text(
                            seller,
                            style: TravexTypography.style(
                              color: TravexColors.white.withValues(alpha: 0.82),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.inventory_2_outlined,
                    label:
                        '$count publication${count > 1 ? 's' : ''}',
                  ),
                  if ((shop.address ?? '').trim().isNotEmpty)
                    _InfoChip(
                      icon: Icons.place_outlined,
                      label: shop.address!.trim(),
                    ),
                ],
              ),
              if ((shop.description ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  shop.description!.trim(),
                  style: TravexTypography.style(
                    color: colors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width - 40;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFE7F6F4),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: TravexColors.primaryDark),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TravexTypography.style(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TravexColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
