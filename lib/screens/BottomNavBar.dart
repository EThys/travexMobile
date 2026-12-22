import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/screens/HomePage.dart';
import 'package:travex/screens/account/ShopFormPage.dart';
import 'package:travex/screens/discover/DiscoverFeedPage.dart';
import 'package:travex/screens/profile/ProfilePage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/widgets/account/sell_gate_sheet.dart';
import 'package:travex/widgets/app/app_toast.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final _storage = GetStorage();
  final _feedKey = GlobalKey<DiscoverFeedPageState>();
  int _index = 0;
  bool _selling = false;

  late final List<Widget> _pages = [
    DiscoverFeedPage(key: _feedKey),
    const HomePage(),
    const _PlaceholderTab(title: 'Vendre', icon: Icons.add_circle_outline),
    const _PlaceholderTab(title: 'Favoris', icon: Icons.favorite_border),
    const ProfilePage(),
  ];

  bool get _feedMode => _index == 0;

  bool get _isLoggedIn {
    final token = _storage.read(StockageKeys.tokenKey);
    return token != null && token.toString().trim().isNotEmpty;
  }

  void _select(int index) {
    if (_index == index) {
      if (index == 0) _feedKey.currentState?.refreshFromTab();
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
    if (index == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _feedKey.currentState?.refreshFromTab();
      });
    }
  }

  Future<void> _onSell() async {
    if (_selling) return;
    HapticFeedback.selectionClick();
    setState(() => _selling = true);
    try {
      while (mounted) {
        final gate = await _readGate();
        if (!mounted || gate.cancelled) return;
        if (gate.ready) {
          await _startProduct();
          return;
        }
        final go = await showModalBottomSheet<bool>(
          context: context,
          showDragHandle: false,
          backgroundColor: TravexColors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => SellGateSheet(
            title: gate.title,
            message: gate.message,
            actionLabel: gate.actionLabel,
            checks: gate.checks,
          ),
        );
        if (go != true || !mounted) return;
        await _openGateAction(gate);
      }
    } finally {
      if (mounted) setState(() => _selling = false);
    }
  }

  Future<_SellGate> _readGate() async {
    if (!_isLoggedIn) {
      return const _SellGate(
        ready: false,
        title: 'Connectez-vous pour vendre',
        message: 'Le bouton + sert à publier un produit. Il faut d’abord un compte Travex.',
        actionLabel: 'Se connecter',
        route: Routes.loginRoute,
        checks: [
          SellGateCheck(label: 'Compte connecté', ok: false),
          SellGateCheck(label: 'Profil vendeur', ok: false),
          SellGateCheck(label: 'Vendeur approuvé', ok: false),
          SellGateCheck(label: 'Boutique active', ok: false),
        ],
      );
    }

    final sellerCall = await SellerProfileCtrl().show(refresh: true);
    final shopsCall = await ShopCtrl().list(refresh: true);
    if (!mounted) return const _SellGate.cancelled();
    if (!sellerCall.success &&
        sellerCall.profile == null &&
        !_absent(sellerCall.message)) {
      AppToast.show(
        context,
        message: sellerCall.message,
        kind: AppToastKind.error,
      );
      return const _SellGate.cancelled();
    }

    final seller = sellerCall.profile;
    final shops = shopsCall.data ?? const <ShopModel>[];
    if (!shopsCall.success && shops.isEmpty && (seller?.canCreateShop ?? false)) {
      AppToast.show(
        context,
        message: shopsCall.message,
        kind: AppToastKind.error,
      );
      return const _SellGate.cancelled();
    }
    final activeShops = shops.where((shop) => shop.status == 'active').toList();
    final logged = true;
    final hasSeller = seller != null;
    final approved = seller?.canCreateShop ?? false;
    final hasActiveShop = activeShops.isNotEmpty;
    final checks = [
      SellGateCheck(label: 'Compte connecté', ok: logged),
      SellGateCheck(label: 'Profil vendeur', ok: hasSeller),
      SellGateCheck(label: 'Vendeur approuvé', ok: approved),
      SellGateCheck(label: 'Boutique active', ok: hasActiveShop),
    ];

    if (seller == null) {
      return _SellGate(
        ready: false,
        title: 'Devenez vendeur',
        message: 'Un compte utilisateur ne vend pas encore. Créez votre profil vendeur en trois étapes.',
        actionLabel: 'Devenir vendeur',
        route: Routes.becomeSellerRoute,
        checks: checks,
      );
    }
    if (seller.verificationStatus == 'rejected') {
      return _SellGate(
        ready: false,
        title: 'Profil vendeur refusé',
        message: 'La vente reste fermée tant que le profil vendeur n’est pas approuvé.',
        actionLabel: 'Voir le profil vendeur',
        route: Routes.becomeSellerRoute,
        checks: checks,
      );
    }
    if (!approved) {
      final pending = seller.verificationStatus != 'approved';
      return _SellGate(
        ready: false,
        title: pending ? 'Approbation en cours' : 'Profil vendeur inactif',
        message: pending
            ? 'Votre profil vendeur est enregistré. La publication s’ouvre dès qu’il est approuvé.'
            : 'Le profil vendeur doit être actif pour créer une boutique et publier un produit.',
        actionLabel: 'Voir le profil vendeur',
        route: Routes.becomeSellerRoute,
        checks: checks,
      );
    }
    if (shops.isEmpty) {
      return _SellGate(
        ready: false,
        title: 'Créez une boutique',
        message: 'Un produit appartient à une boutique. Créez-en une avant de publier.',
        actionLabel: 'Créer une boutique',
        route: Routes.shopFormRoute,
        shopNames: const [],
        checks: checks,
      );
    }
    if (!hasActiveShop) {
      return _SellGate(
        ready: false,
        title: 'Boutique inactive',
        message: 'La publication demande une boutique active. Ouvrez vos boutiques pour continuer.',
        actionLabel: 'Voir mes boutiques',
        route: Routes.shopsRoute,
        checks: checks,
      );
    }
    return _SellGate(
      ready: true,
      title: '',
      message: '',
      actionLabel: '',
      checks: checks,
      shopNames: shops.map((shop) => shop.name).toList(),
    );
  }

  Future<void> _openGateAction(_SellGate gate) async {
    if (gate.route == Routes.shopFormRoute) {
      await Navigator.of(context).pushNamed(
        Routes.shopFormRoute,
        arguments: ShopFormArgs(existingNames: gate.shopNames),
      );
      return;
    }
    if (gate.route == null) return;
    await Navigator.of(context).pushNamed(gate.route!);
  }

  Future<void> _startProduct() async {
    final saved = await Navigator.of(context).pushNamed(Routes.productFormRoute);
    if (!mounted) return;
    if (saved is ProductModel) {
      await Navigator.of(context).pushNamed(
        Routes.productManageRoute,
        arguments: saved.id,
      );
    }
  }

  bool _absent(String message) {
    final text = message.toLowerCase();
    return text.contains('introuvable') || text.contains('pas encore');
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_feedMode || dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor:
            _feedMode ? TravexColors.primaryDark : colors.canvas,
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: _MarketDock(
          index: _index,
          selling: _selling,
          onSelected: _select,
          onSell: _onSell,
        ),
      ),
    );
  }
}

class _SellGate {
  final bool ready;
  final bool cancelled;
  final String title;
  final String message;
  final String actionLabel;
  final String? route;
  final List<String> shopNames;
  final List<SellGateCheck> checks;

  const _SellGate({
    required this.ready,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.checks,
    this.route,
    this.shopNames = const [],
  }) : cancelled = false;

  const _SellGate.cancelled()
      : ready = false,
        cancelled = true,
        title = '',
        message = '',
        actionLabel = '',
        route = null,
        shopNames = const [],
        checks = const [];
}

class _DockTab {
  final IconData icon;
  final IconData active;
  final String label;

  const _DockTab(this.icon, this.active, this.label);
}

class _MarketDock extends StatelessWidget {
  final int index;
  final bool selling;
  final ValueChanged<int> onSelected;
  final VoidCallback onSell;

  const _MarketDock({
    required this.index,
    required this.selling,
    required this.onSelected,
    required this.onSell,
  });

  static const _tabs = <_DockTab>[
    _DockTab(Icons.bolt_outlined, Icons.bolt_rounded, 'Pour vous'),
    _DockTab(Icons.storefront_outlined, Icons.storefront_rounded, 'Market'),
    _DockTab(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Favoris'),
    _DockTab(Icons.person_outline_rounded, Icons.person_rounded, 'Compte'),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
          child: SizedBox(
            height: 92,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: TravexColors.white,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(
                        color: TravexColors.primaryDark.withValues(alpha: 0.10),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _item(context, 0, _tabs[0]),
                      _item(context, 1, _tabs[1]),
                      const SizedBox(width: 76),
                      _item(context, 3, _tabs[2]),
                      _item(context, 4, _tabs[3]),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  child: _sellButton(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int tabIndex, _DockTab tab) {
    final selected = index == tabIndex;
    final ink = selected ? TravexColors.primary : TravexColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: tab.label,
        child: InkWell(
          onTap: () => onSelected(tabIndex),
          borderRadius: BorderRadius.circular(22),
          child: Center(
            child: Icon(
              selected ? tab.active : tab.icon,
              size: 26,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sellButton() {
    return Semantics(
      button: true,
      label: 'Publier',
      child: GestureDetector(
        onTap: selling ? null : onSell,
        child: Container(
          width: 78,
          height: 78,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: TravexColors.primary.withValues(alpha: 0.16),
          ),
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: TravexColors.gradientBrand,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: TravexColors.primary.withValues(alpha: 0.38),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: selling
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: TravexColors.white,
                    ),
                  )
                : const Icon(Icons.add_rounded, color: TravexColors.white, size: 32),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderTab({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
