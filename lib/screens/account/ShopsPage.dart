import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/screens/account/ShopFormPage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';

class ShopsPage extends StatefulWidget {
  const ShopsPage({super.key});

  @override
  State<ShopsPage> createState() => _ShopsPageState();
}

class _ShopsPageState extends State<ShopsPage> {
  final _shops = ShopCtrl();
  List<ShopModel> _items = [];
  bool _loading = true;
  bool _canCreate = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_items.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final seller = await SellerProfileCtrl().show(refresh: refresh);
    final result = await _shops.list(refresh: refresh);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _canCreate = seller.profile?.canCreateShop ?? false;
      if (result.success) {
        _items = result.data ?? [];
        _error = null;
      } else if (_items.isEmpty) {
        _error = result.message;
      }
    });
    if (!result.success && _items.isNotEmpty && mounted) {
      _toast(result.message, ok: false);
    }
  }

  Future<void> _openForm({ShopModel? shop}) async {
    if (shop == null && !_canCreate) {
      _toast(
        'Votre profil vendeur doit être approuvé pour créer une boutique.',
        ok: false,
      );
      return;
    }
    final saved = await Navigator.of(context).pushNamed(
      Routes.shopFormRoute,
      arguments: ShopFormArgs(
        shop: shop,
        existingNames: _items.map((item) => item.name).toList(),
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _remove(ShopModel shop) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retirer cette boutique ?',
                style: TravexTypography.style(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '« ${shop.name} » ne sera plus visible. Cette action concerne uniquement vos boutiques.',
                style: TravexTypography.style(
                  color: TravexColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: TravexColors.error),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Retirer'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    final result = await _shops.remove(shop.id);
    if (!mounted) return;
    _toast(result.message, ok: result.success);
    if (result.success) _load();
  }

  void _toast(String message, {required bool ok}) {
    AppToast.show(
      context,
      message: message,
      kind: ok ? AppToastKind.success : AppToastKind.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TravexColors.white,
      appBar: AppBar(title: const Text('Mes boutiques')),
      bottomNavigationBar: _loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton.icon(
                  onPressed: _canCreate ? () => _openForm() : null,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    _canCreate
                        ? 'Créer une boutique'
                        : 'Création après approbation',
                  ),
                ),
              ),
            ),
      body: _loading
          ? const AddressCardsShimmer()
          : TravexPullRefresh(
              onRefresh: () => _load(refresh: true),
              child: _body(),
            ),
    );
  }

  Widget _body() {
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          const Icon(Icons.storefront_outlined, size: 42, color: TravexColors.textMuted),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TravexTypography.style(color: TravexColors.textMuted, height: 1.4),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: TextButton(onPressed: _load, child: const Text('Réessayer'))),
        ],
      );
    }
    if (_items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TravexColors.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              size: 36,
              color: TravexColors.primaryDark,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Aucune boutique',
            style: TravexTypography.style(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _canCreate
                ? 'Créez votre première boutique. Elle n’est visible que pour votre compte vendeur.'
                : 'Votre profil vendeur doit être approuvé et actif avant de créer une boutique.',
            style: TravexTypography.style(
              fontSize: 15,
              color: TravexColors.textMuted,
              height: 1.45,
            ),
          ),
        ],
      );
    }

    return SlidableAutoCloseBehavior(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final shop = _items[index];
          return _ShopTile(
            shop: shop,
            onEdit: () => _openForm(shop: shop),
            onDelete: () => _remove(shop),
          );
        },
      ),
    );
  }
}

class _ShopTile extends StatelessWidget {
  final ShopModel shop;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ShopTile({
    required this.shop,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final detail = [
      if ((shop.address ?? '').trim().isNotEmpty) shop.address!.trim(),
      if ((shop.phone ?? '').trim().isNotEmpty) shop.phone!.trim(),
      if ((shop.description ?? '').trim().isNotEmpty) shop.description!.trim(),
    ];
    return Slidable(
      key: ValueKey(shop.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.28,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: TravexColors.error,
            foregroundColor: TravexColors.white,
            icon: Icons.close_rounded,
            label: 'Retirer',
            borderRadius: BorderRadius.circular(22),
          ),
        ],
      ),
      child: Material(
        color: TravexColors.white,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: TravexColors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE7E9EE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C0F172A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 44, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F6F4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: TravexColors.primaryDark,
                        size: 20,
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
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (detail.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              detail.first,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TravexTypography.style(
                                fontSize: 13.5,
                                height: 1.35,
                                color: TravexColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onEdit();
                      },
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: TravexColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: IconButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onDelete();
                  },
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: TravexColors.error,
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
