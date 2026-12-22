import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/data/catalog_listing.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_search_field.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/product/product_card.dart';

/// Recherche des publications de la marketplace.
class SearchPage extends StatefulWidget {
  final String initialQuery;

  const SearchPage({super.key, this.initialQuery = ''});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _catalog = CatalogBrowseCtrl();
  late final TextEditingController _query;
  Timer? _debounce;
  List<TravexListing> _results = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _search();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), _search);
  }

  Future<void> _search() async {
    final query = _query.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _catalog.products(
      refresh: true,
      allowCache: false,
      query: query,
    );
    if (!mounted || _query.text.trim() != query) return;
    setState(() {
      _loading = false;
      _results = result.data ?? const [];
      _error = result.success ? null : result.message;
    });
  }

  void _open(TravexListing listing) {
    Navigator.of(context).pushNamed(
      Routes.productDetailRoute,
      arguments: ProductDetailArgs(
        listing: listing,
        similar: similarCatalogListings(listing, _results),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F8FA),
          title: const Text('Recherche'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: AppSearchField(
                controller: _query,
                autofocus: true,
                hint: 'Produit, boutique ou catégorie',
                onChanged: _onChanged,
                onSubmitted: (_) => _search(),
              ),
            ),
            Expanded(
              child: TravexPullRefresh(
                onRefresh: _search,
                child: _body(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _results.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        children: [
          const SizedBox(height: 48),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TravexTypography.style(color: TravexColors.textMuted),
          ),
        ],
      );
    }
    if (_results.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        children: [
          const SizedBox(height: 48),
          Text(
            _query.text.trim().isEmpty
                ? 'Aucune publication pour le moment.'
                : 'Aucun résultat pour « ${_query.text.trim()} ».',
            textAlign: TextAlign.center,
            style: TravexTypography.style(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        return ProductCard(
          title: item.title,
          price: item.price,
          imageUrl: item.coverUrl,
          currency: item.currency,
          subtitle: item.category.isEmpty ? item.sellerName : item.category,
          isNew: item.isNew,
          animationIndex: index,
          onTap: () => _open(item),
        );
      },
    );
  }
}
