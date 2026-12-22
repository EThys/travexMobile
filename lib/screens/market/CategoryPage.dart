import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/data/home_categories.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/product/product_card.dart';

enum _CatalogFilter { all, kinshasa, abroad, promo, fresh }

enum _CatalogSort { featured, priceAsc, priceDesc, rating }

class CategoryPage extends StatefulWidget {
  final HomeCategory category;

  const CategoryPage({super.key, required this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _catalog = CatalogBrowseCtrl();
  final Set<String> _liked = {};
  List<TravexListing> _source = const [];
  bool _loading = true;
  _CatalogFilter _filter = _CatalogFilter.all;
  _CatalogSort _sort = _CatalogSort.featured;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final categoryId = int.tryParse(widget.category.id);
    final result = await _catalog.products(
      refresh: true,
      categoryId: widget.category.id == 'all' ? null : categoryId,
    );
    if (!mounted) return;
    var items = result.data ?? const <TravexListing>[];
    if (widget.category.id != 'all' && categoryId == null) {
      items = items
          .where((item) => item.category == widget.category.label)
          .toList();
    }
    setState(() {
      _loading = false;
      _source = items;
    });
  }

  List<TravexListing> get _visible {
    final source = List<TravexListing>.of(_source);
    final filtered = source.where((item) {
      switch (_filter) {
        case _CatalogFilter.kinshasa:
          return !item.isOutsideCongo;
        case _CatalogFilter.abroad:
          return item.isOutsideCongo;
        case _CatalogFilter.promo:
          return item.compareAtPrice != null && item.compareAtPrice! > item.price;
        case _CatalogFilter.fresh:
          return item.isNew;
        case _CatalogFilter.all:
          return true;
      }
    }).toList();
    switch (_sort) {
      case _CatalogSort.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case _CatalogSort.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case _CatalogSort.rating:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case _CatalogSort.featured:
        break;
    }
    return filtered;
  }

  void _open(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarCatalogListings(listing, _source),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final items = _visible;
    final countLabel = items.length == 1 ? '1 annonce' : '${items.length} annonces';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.canvas,
        appBar: AppBar(
          backgroundColor: colors.canvas,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            widget.category.label,
            style: TravexTypography.style(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: colors.text,
            ),
          ),
          actions: [
            PopupMenuButton<_CatalogSort>(
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (context) => const [
                PopupMenuItem(value: _CatalogSort.featured, child: Text('En vedette')),
                PopupMenuItem(value: _CatalogSort.priceAsc, child: Text('Prix croissant')),
                PopupMenuItem(value: _CatalogSort.priceDesc, child: Text('Prix décroissant')),
                PopupMenuItem(value: _CatalogSort.rating, child: Text('Mieux notés')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.swap_vert_rounded, color: colors.text),
              ),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _FilterChip(
                    label: 'Tous',
                    selected: _filter == _CatalogFilter.all,
                    onTap: () => setState(() => _filter = _CatalogFilter.all),
                  ),
                  _FilterChip(
                    label: 'Kinshasa',
                    selected: _filter == _CatalogFilter.kinshasa,
                    onTap: () => setState(() => _filter = _CatalogFilter.kinshasa),
                  ),
                  _FilterChip(
                    label: 'Hors du pays',
                    selected: _filter == _CatalogFilter.abroad,
                    onTap: () => setState(() => _filter = _CatalogFilter.abroad),
                  ),
                  _FilterChip(
                    label: 'Promos',
                    selected: _filter == _CatalogFilter.promo,
                    onTap: () => setState(() => _filter = _CatalogFilter.promo),
                  ),
                  _FilterChip(
                    label: 'Neuf',
                    selected: _filter == _CatalogFilter.fresh,
                    onTap: () => setState(() => _filter = _CatalogFilter.fresh),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                countLabel,
                style: TravexTypography.style(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Aucune annonce pour ce filtre dans ${widget.category.label}.',
                          textAlign: TextAlign.center,
                          style: TravexTypography.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.muted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.56,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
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
                          heroTag: 'cat-${widget.category.id}-${item.id}',
                          onTap: () => _open(item),
                          onFavoriteChanged: (liked) {
                            setState(() {
                              if (liked) {
                                _liked.add(item.id);
                              } else {
                                _liked.remove(item.id);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? TravexColors.primary : colors.card,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? TravexColors.primary : colors.line,
              ),
            ),
            child: Text(
              label,
              style: TravexTypography.style(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? TravexColors.textMain : colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
