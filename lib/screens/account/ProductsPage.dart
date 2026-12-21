import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/ProductCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_button.dart';
import 'package:travex/widgets/app/app_skeleton.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/product/product_shared.dart';

enum _SaleFilter { all, published, draft }

/// Publications du vendeur connecté.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _products = ProductCtrl();
  List<ProductModel> _items = [];
  bool _loading = true;
  bool _canCreate = false;
  String? _error;
  _SaleFilter _filter = _SaleFilter.all;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
  }

  List<ProductModel> get _visible {
    return switch (_filter) {
      _SaleFilter.all => _items,
      _SaleFilter.published =>
        _items.where((item) => item.isPublished).toList(),
      _SaleFilter.draft => _items.where((item) => !item.isPublished).toList(),
    };
  }

  Future<void> _load({bool refresh = false}) async {
    if (_items.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final seller = await SellerProfileCtrl().show(refresh: refresh);
    final shops = await ShopCtrl().list(refresh: refresh);
    final result = await _products.list(refresh: refresh);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _canCreate = (seller.profile?.canCreateShop ?? false) &&
          (shops.data ?? []).any((shop) => shop.status == 'active');
      if (result.success) {
        _items = result.data ?? [];
        _error = null;
      } else if (_items.isEmpty) {
        _error = result.message;
      }
    });
    if (!result.success && _items.isNotEmpty && mounted) {
      AppToast.show(context, message: result.message, kind: AppToastKind.error);
    }
  }

  Future<void> _openForm({ProductModel? product}) async {
    if (product == null && !_canCreate) {
      AppToast.show(
        context,
        message:
            'Il faut un profil vendeur approuvé et une boutique active pour ajouter un produit.',
        kind: AppToastKind.warning,
      );
      return;
    }
    final saved = await Navigator.of(context).pushNamed(
      Routes.productFormRoute,
      arguments: product,
    );
    if (!mounted) return;
    if (saved is ProductModel) {
      await _openManage(saved);
      return;
    }
    if (saved == true) _load(refresh: true);
  }

  Future<void> _openManage(ProductModel product) async {
    await Navigator.of(context).pushNamed(
      Routes.productManageRoute,
      arguments: product.id,
    );
    if (mounted) _load(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final published = _items.where((item) => item.isPublished).length;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: TravexPullRefresh(
          onRefresh: () => _load(refresh: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _header(colors, published)),
              if (_loading)
                const SliverToBoxAdapter(child: _SalesSkeleton())
              else if (_error != null && _items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _message(colors, _error!),
                )
              else if (_items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _empty(colors),
                )
              else ...[
                SliverToBoxAdapter(child: _filters(colors, published)),
                if (_visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _message(
                      colors,
                      _filter == _SaleFilter.published
                          ? 'Aucune vente publiée pour le moment.'
                          : 'Aucun brouillon pour le moment.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                    sliver: SliverList.separated(
                      itemCount: _visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final product = _visible[index];
                        return _SaleCard(
                          product: product,
                          onOpen: () => _openManage(product),
                          onEdit: () => _openForm(product: product),
                        );
                      },
                    ),
                  ),
              ],
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          backgroundColor: TravexColors.primaryDark,
          foregroundColor: TravexColors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nouvelle vente'),
        ),
      ),
    );
  }

  Widget _header(TravexScheme colors, int published) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 16, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back_rounded, color: colors.text),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ventes',
                    style: TravexTypography.style(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    _items.isEmpty
                        ? 'Publiez vos articles depuis ici'
                        : '${_items.length} article${_items.length > 1 ? 's' : ''} · $published publié${published > 1 ? 's' : ''}',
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
      ),
    );
  }

  Widget _filters(TravexScheme colors, int published) {
    final drafts = _items.length - published;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          _FilterChip(
            label: 'Tous',
            count: _items.length,
            selected: _filter == _SaleFilter.all,
            onTap: () => setState(() => _filter = _SaleFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Publiés',
            count: published,
            selected: _filter == _SaleFilter.published,
            onTap: () => setState(() => _filter = _SaleFilter.published),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Brouillons',
            count: drafts,
            selected: _filter == _SaleFilter.draft,
            onTap: () => setState(() => _filter = _SaleFilter.draft),
          ),
        ],
      ),
    );
  }

  Widget _empty(TravexScheme colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: TravexColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: TravexColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Aucune vente',
            style: TravexTypography.style(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _canCreate
                ? 'Ajoutez un article, ses photos, puis publiez-le quand vous voulez.'
                : 'Un profil vendeur approuvé et une boutique active sont nécessaires.',
            textAlign: TextAlign.center,
            style: TravexTypography.style(
              color: colors.muted,
              height: 1.4,
            ),
          ),
          if (_canCreate) ...[
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: AppButton(
                label: 'Ajouter un article',
                icon: Icons.add_rounded,
                onPressed: () => _openForm(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _message(TravexScheme colors, String text) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TravexTypography.style(color: colors.muted, height: 1.4),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Expanded(
      child: Material(
        color: selected ? TravexColors.primaryDark : colors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(
                  label,
                  style: TravexTypography.style(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: selected ? TravexColors.white : colors.text,
                  ),
                ),
                Text(
                  '$count',
                  style: TravexTypography.style(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? TravexColors.white.withValues(alpha: 0.78)
                        : colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  const _SaleCard({
    required this.product,
    required this.onOpen,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final photos = [
      for (final path in product.imageUrls) ProfileCtrl.mediaUrl(path),
    ].whereType<String>().toList();
    final price = product.currency?.symbol == null
        ? '${product.price}'
        : '${product.price} ${product.currency!.symbol}';
    final variants = product.variants.where((item) => item.isActive).length;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 86,
                  height: 86,
                  child: photos.isEmpty
                      ? ColoredBox(
                          color: colors.canvas,
                          child: Icon(
                            Icons.photo_library_outlined,
                            color: colors.muted,
                          ),
                        )
                      : ProductNetworkImage(
                          url: photos.first,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TravexTypography.style(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      price,
                      style: TravexTypography.style(
                        color: TravexColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _StatusPill(
                          label: product.isPublished ? 'Publié' : 'Brouillon',
                          tone: product.isPublished
                              ? TravexColors.success
                              : colors.muted,
                        ),
                        if (photos.length > 1)
                          _StatusPill(
                            label: '${photos.length} photos',
                            tone: colors.muted,
                          ),
                        if (variants > 0)
                          _StatusPill(
                            label: '$variants variante${variants > 1 ? 's' : ''}',
                            tone: colors.muted,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.shop?.name ?? 'Boutique',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TravexTypography.style(
                        fontSize: 12,
                        color: colors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: Icon(Icons.edit_rounded, size: 20, color: colors.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color tone;

  const _StatusPill({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TravexTypography.style(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: tone,
        ),
      ),
    );
  }
}

class _SalesSkeleton extends StatelessWidget {
  const _SalesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          for (var i = 0; i < 4; i++) ...[
            const AppSkeleton(height: 110, radius: 22),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
