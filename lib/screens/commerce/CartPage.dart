import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:travex/controllers/CartCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/models/cart_item_model.dart';
import 'package:travex/models/cart_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_button.dart';
import 'package:travex/widgets/app/app_skeleton.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/commerce/cart_item_card.dart';
import 'package:travex/widgets/product/product_shared.dart';

class _RemovedLine {
  final int productId;
  final int? variantId;
  final int quantity;
  final String title;

  const _RemovedLine({
    required this.productId,
    required this.variantId,
    required this.quantity,
    required this.title,
  });
}

/// Panier de l'utilisateur connecté.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _carts = CartCtrl();
  CartModel? _cart;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  final List<_RemovedLine> _removed = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await _carts.show();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _cart = result.cart;
      _error = result.success ? null : result.message;
    });
  }

  void _toast(CartCall result) {
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
  }

  Future<void> _apply(
    Future<CartCall> call, {
    List<CartItemModel> removed = const [],
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await call;
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.success) {
        _cart = result.cart;
        _error = null;
        for (final item in removed.reversed) {
          _removed.insert(
            0,
            _RemovedLine(
              productId: item.productId,
              variantId: item.variantId,
              quantity: item.quantity,
              title: [
                item.title,
                if ((item.variantName ?? '').trim().isNotEmpty) item.variantName!,
              ].join(' · '),
            ),
          );
        }
      }
    });
    if (removed.isNotEmpty && result.success) {
      HapticFeedback.lightImpact();
    }
    _toast(result);
  }

  Future<void> _restore(_RemovedLine line) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await _carts.add(
      productId: line.productId,
      quantity: line.quantity,
      variantId: line.variantId,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.success) {
        _cart = result.cart;
        _removed.remove(line);
      }
    });
    if (result.success) HapticFeedback.selectionClick();
    _toast(result);
  }

  Future<void> _confirmClear(List<CartItemModel> items) async {
    final colors = TravexScheme.of(context);
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: TravexColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.delete_sweep_outlined,
                  color: TravexColors.error,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Vider le panier',
                style: TravexTypography.style(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tous les articles seront retirés. Vous pourrez les remettre juste après.',
                textAlign: TextAlign.center,
                style: TravexTypography.style(
                  fontSize: 14,
                  height: 1.4,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Vider',
                variant: AppButtonVariant.danger,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Annuler',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        );
      },
    );
    if (accepted == true && mounted) {
      await _apply(_carts.clear(), removed: List.of(items));
    }
  }

  List<List<CartItemModel>> _groups(List<CartItemModel> items) {
    final order = <int>[];
    final grouped = <int, List<CartItemModel>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.productId, () {
        order.add(item.productId);
        return <CartItemModel>[];
      }).add(item);
    }
    return [for (final id in order) grouped[id]!];
  }

  List<List<CartItemModel>> _shopGroups(List<CartItemModel> items) {
    final order = <String>[];
    final grouped = <String, List<CartItemModel>>{};
    for (final item in items) {
      final key = '${item.shopId ?? 0}|${item.shopName ?? 'Boutique'}';
      grouped.putIfAbsent(key, () {
        order.add(key);
        return <CartItemModel>[];
      }).add(item);
    }
    return [for (final key in order) grouped[key]!];
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final cart = _cart;
    final items = cart?.items ?? const <CartItemModel>[];
    final currency = cart?.currencyLabel ?? '';
    final needsLogin = _error != null && _error!.contains('Connectez-vous');
    final shops = items.map((item) => item.shopName ?? 'Boutique').toSet();

    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: colors.canvas,
        body: _loading
            ? const _CartSkeleton()
            : TravexPullRefresh(
                onRefresh: _load,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(child: _header(colors, items, shops.length)),
                    if (_busy)
                      const SliverToBoxAdapter(
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          color: TravexColors.primary,
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    if (items.isEmpty && _removed.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _empty(colors, needsLogin),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            for (final line in _removed)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _RestoreBanner(
                                  line: line,
                                  busy: _busy,
                                  onRestore: () => _restore(line),
                                ),
                              ),
                            for (final shop in _shopGroups(items)) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10, top: 6),
                                child: _ShopGroupHeader(
                                  name: shop.first.shopName ?? 'Boutique',
                                  count: shop.fold<int>(
                                    0,
                                    (sum, item) => sum + item.quantity,
                                  ),
                                ),
                              ),
                              for (final group in _groups(shop)) ...[
                                if (group.length > 1)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8, top: 2),
                                    child: _ProductGroupHeader(
                                      title: group.first.title,
                                      productPrice: group.first.productPrice,
                                      currency: currency,
                                      variantCount: group.length,
                                    ),
                                  ),
                                for (var i = 0; i < group.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _Enter(
                                      key: ValueKey('cart-${group[i].id}'),
                                      index: i,
                                      child: CartItemCard(
                                        item: TravexCartItem(
                                          id: '${group[i].id}',
                                          title: group[i].title,
                                          imageUrl: ProfileCtrl.mediaUrl(
                                            group[i].imageUrl,
                                          ),
                                          variantLabel: group[i].variantName ??
                                              (group.length > 1
                                                  ? 'Sans variante'
                                                  : null),
                                          priceHint: group[i].priceHint,
                                          sellerName: null,
                                          unitPrice: group[i].unitPrice,
                                          currency: currency,
                                          quantity: group[i].quantity,
                                          maxQuantity: 999,
                                          subtotal: group[i].subtotal,
                                        ),
                                        onQuantityChanged: (quantity) => _apply(
                                          _carts.updateQuantity(
                                            itemId: group[i].id,
                                            quantity: quantity,
                                          ),
                                        ),
                                        onRemove: () => _apply(
                                          _carts.remove(group[i].id),
                                          removed: [group[i]],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
        bottomNavigationBar: items.isEmpty
            ? null
            : _CheckoutBar(
                quantity: cart!.summary.totalQuantity,
                total: cart.total,
                currency: currency,
                busy: _busy,
                onContinue: () =>
                    Navigator.of(context).pushNamed(Routes.checkoutRoute),
              ),
      ),
    );
  }

  Widget _header(TravexScheme colors, List<CartItemModel> items, int shops) {
    final count = items.fold<int>(0, (sum, item) => sum + item.quantity);
    final currency = _cart?.currencyLabel ?? '';
    final subtitle = items.isEmpty
        ? 'Ajoutez un article pour commencer'
        : '$count article${count > 1 ? 's' : ''}'
            '${shops > 1 ? ' · $shops boutiques' : ''}'
            '${currency.isEmpty ? '' : ' · prix en $currency'}';
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 12, 12),
        child: Row(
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
                    'Panier',
                    style: TravexTypography.style(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      color: colors.text,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      subtitle,
                      key: ValueKey(subtitle),
                      style: TravexTypography.style(
                        fontSize: 13,
                        color: colors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (items.isNotEmpty)
              IconButton(
                tooltip: 'Vider',
                onPressed: _busy ? null : () => _confirmClear(items),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }

  Widget _empty(TravexScheme colors, bool needsLogin) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              gradient: TravexColors.gradientBrand,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: TravexColors.primary.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: TravexColors.white,
              size: 46,
            ),
          )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .moveY(begin: 0, end: -8, duration: 900.ms, curve: Curves.easeInOut),
          const SizedBox(height: 22),
          Text(
            needsLogin ? 'Connectez-vous' : 'Votre panier est vide',
            textAlign: TextAlign.center,
            style: TravexTypography.style(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            needsLogin
                ? 'Le panier est lié à votre compte. Connectez-vous pour retrouver vos articles.'
                : 'Les produits et leurs variantes apparaissent ici, avec le prix calculé pour vous.',
            textAlign: TextAlign.center,
            style: TravexTypography.style(
              fontSize: 14,
              height: 1.45,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: AppButton(
              label: needsLogin ? 'Se connecter' : 'Explorer',
              icon: needsLogin ? Icons.login_rounded : Icons.storefront_outlined,
              onPressed: () {
                if (needsLogin) {
                  Navigator.of(context).pushNamed(Routes.loginRoute);
                } else {
                  Navigator.of(context).maybePop();
                }
              },
            ),
          ),
        ],
      ).animate().fadeIn(duration: 280.ms).moveY(begin: 12, end: 0),
    );
  }
}

class _ShopGroupHeader extends StatelessWidget {
  final String name;
  final int count;

  const _ShopGroupHeader({required this.name, required this.count});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: TravexColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            size: 18,
            color: TravexColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: colors.text,
            ),
          ),
        ),
        Text(
          '$count article${count > 1 ? 's' : ''}',
          style: TravexTypography.style(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: colors.muted,
          ),
        ),
      ],
    );
  }
}

class _ProductGroupHeader extends StatelessWidget {
  final String title;
  final num productPrice;
  final String currency;
  final int variantCount;

  const _ProductGroupHeader({
    required this.title,
    required this.productPrice,
    required this.currency,
    required this.variantCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$variantCount variantes · prix de l’article ${formatTravexMoney(productPrice, currency: currency)}',
            style: TravexTypography.style(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestoreBanner extends StatelessWidget {
  final _RemovedLine line;
  final bool busy;
  final VoidCallback onRestore;

  const _RestoreBanner({
    required this.line,
    required this.busy,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Material(
      color: TravexColors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          children: [
            const Icon(Icons.undo_rounded, color: TravexColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TravexTypography.style(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    'Retiré · ${line.quantity} article${line.quantity > 1 ? 's' : ''}',
                    style: TravexTypography.style(
                      fontSize: 12,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: busy ? null : onRestore,
              child: const Text('Remettre'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: -0.15, end: 0);
  }
}

class _CheckoutBar extends StatelessWidget {
  final int quantity;
  final num total;
  final String currency;
  final bool busy;
  final VoidCallback onContinue;

  const _CheckoutBar({
    required this.quantity,
    required this.total,
    required this.currency,
    required this.busy,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    '$quantity article${quantity > 1 ? 's' : ''}',
                    style: TravexTypography.style(
                      color: colors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Total',
                    style: TravexTypography.style(
                      color: colors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _RollingMoney(
                    value: total,
                    currency: currency,
                    color: colors.text,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Continuer',
                icon: Icons.arrow_forward_rounded,
                enabled: !busy,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 240.ms).moveY(begin: 16, end: 0);
  }
}

class _RollingMoney extends StatefulWidget {
  final num value;
  final String currency;
  final Color color;

  const _RollingMoney({
    required this.value,
    required this.currency,
    required this.color,
  });

  @override
  State<_RollingMoney> createState() => _RollingMoneyState();
}

class _RollingMoneyState extends State<_RollingMoney> {
  late num _from = widget.value;

  @override
  void didUpdateWidget(covariant _RollingMoney oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _from = oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _from.toDouble(), end: widget.value.toDouble()),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(
          formatTravexMoney(value, currency: widget.currency),
          style: TravexTypography.style(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _Enter extends StatefulWidget {
  final Widget child;
  final int index;

  const _Enter({super.key, required this.child, required this.index});

  @override
  State<_Enter> createState() => _EnterState();
}

class _EnterState extends State<_Enter> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        (widget.index * 0.06).clamp(0, 0.4),
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

class _CartSkeleton extends StatelessWidget {
  const _CartSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          AppSkeleton.line(width: 120, height: 28),
          SizedBox(height: 8),
          AppSkeleton.line(width: 160, height: 14),
          SizedBox(height: 22),
          AppSkeleton.card(height: 128),
          SizedBox(height: 12),
          AppSkeleton.card(height: 128),
          SizedBox(height: 12),
          AppSkeleton.card(height: 128),
        ],
      ),
    );
  }
}
