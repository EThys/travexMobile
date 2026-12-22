import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_search_field.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/market/market_shop_card.dart';

/// Liste Market des boutiques visibles.
class CatalogShopsPage extends StatefulWidget {
  const CatalogShopsPage({super.key});

  @override
  State<CatalogShopsPage> createState() => _CatalogShopsPageState();
}

class _CatalogShopsPageState extends State<CatalogShopsPage> {
  final _catalog = CatalogBrowseCtrl();
  final _query = TextEditingController();
  List<ShopModel> _shops = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_shops.isEmpty) {
      final cached = await _catalog.shops();
      if (mounted && cached.data != null && cached.data!.isNotEmpty) {
        setState(() {
          _shops = cached.data!;
          _loading = false;
        });
      }
    }
    final result = await _catalog.shops(refresh: refresh || _shops.isEmpty);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.data != null && result.data!.isNotEmpty) {
        _shops = result.data!;
      }
      _error = result.success ? null : result.message;
    });
  }

  List<ShopModel> get _visible {
    final search = _query.text.trim().toLowerCase();
    if (search.isEmpty) return _shops;
    return _shops.where((shop) {
      final haystack = [
        shop.name,
        shop.address ?? '',
        shop.description ?? '',
        shop.sellerProfile?.displayName ?? '',
      ].join(' ').toLowerCase();
      return haystack.contains(search);
    }).toList();
  }

  void _open(ShopModel shop) {
    Navigator.of(context).pushNamed(
      Routes.catalogShopRoute,
      arguments: shop.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final shops = _visible;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: TravexPullRefresh(
          onRefresh: () => _load(refresh: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header(colors)),
              if (_loading && _shops.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: FormShimmer(lines: 6),
                  ),
                )
              else if (shops.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _empty(colors),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  sliver: SliverList.separated(
                    itemCount: shops.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final shop = shops[index];
                      return MarketShopCard(
                        shop: shop,
                        wide: true,
                        onTap: () => _open(shop),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(TravexScheme colors) {
    final count = _shops.length;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Boutiques',
                        style: TravexTypography.style(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        count == 0
                            ? 'Les boutiques du Market'
                            : '$count boutique${count > 1 ? 's' : ''}',
                        style: TravexTypography.style(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: AppSearchField(
                controller: _query,
                hint: 'Rechercher une boutique',
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(TravexScheme colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F6F4),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: TravexColors.primaryDark,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _error ??
                (_query.text.trim().isEmpty
                    ? 'Aucune boutique pour le moment.'
                    : 'Aucune boutique ne correspond à cette recherche.'),
            textAlign: TextAlign.center,
            style: TravexTypography.style(color: colors.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}
