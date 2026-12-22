import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/controllers/AuthentificationCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/utils/offline_network_image.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_theme_controller.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/travex_intents.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/travex_dock_inset.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';
import 'package:travex/widgets/product/product_shared.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _storage = GetStorage();
  SellerProfileModel? _seller;

  @override
  void initState() {
    super.initState();
    _loadSeller();
  }

  Future<void> _loadSeller({bool refresh = false}) async {
    if (!_isLoggedIn) {
      if (_seller != null && mounted) setState(() => _seller = null);
      return;
    }
    final call = await SellerProfileCtrl().show(refresh: refresh);
    if (!mounted) return;
    final absent = call.message.toLowerCase().contains('introuvable') ||
        call.message.toLowerCase().contains('pas encore');
    if (call.profile != null || absent || !refresh) {
      setState(() => _seller = call.profile);
    }
  }

  bool get _isLoggedIn {
    final token = _storage.read(StockageKeys.tokenKey);
    return token != null && token.toString().trim().isNotEmpty;
  }

  String get _displayName {
    final pending = _storage.read('pending_register_name');
    if (pending is String && pending.trim().isNotEmpty) return pending.trim();
    final user = _storage.read(StockageKeys.userKey);
    if (user is Map) {
      final name = user['full_name'] ??
          user['name'] ??
          user['fullName'] ??
          user['username'];
      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }
    }
    return _isLoggedIn ? 'Voyageur Travex' : 'Invité';
  }

  String get _contact {
    final pending = _storage.read('pending_register_contact');
    if (pending is String && pending.trim().isNotEmpty) return pending.trim();
    final user = _storage.read(StockageKeys.userKey);
    if (user is Map) {
      final c = user['email'] ?? user['phone'] ?? user['contact'];
      if (c != null) return c.toString();
    }
    return _isLoggedIn ? 'Compte Travex' : 'Connectez-vous pour synchroniser';
  }

  String? get _intentId => _storage.read(StockageKeys.userIntentKey)?.toString();

  String? get _sellerMark {
    final seller = _seller;
    if (seller == null) return null;
    if (seller.canCreateShop) return 'approved';
    if (seller.verificationStatus == 'rejected') return 'rejected';
    return 'pending';
  }

  String? get _intentLabel {
    final id = _intentId;
    if (id == null || id.isEmpty) return null;
    return travexIntents
        .where((e) => e.id == id)
        .map((e) => e.title)
        .firstOrNull;
  }

  void _setDark(bool value) {
    TravexThemeController.instance.setDark(value);
    setState(() {});
  }

  _MenuItemData _darkModeItem(BuildContext context) {
    final dark = TravexThemeController.instance.isDark(context);
    return _MenuItemData(
      icon: Icons.dark_mode_rounded,
      title: 'Mode sombre',
      subtitle: dark ? 'Activé' : 'Désactivé',
      toggle: dark,
      onToggle: _setDark,
      onTap: () => _setDark(!dark),
    );
  }

  Future<void> _logout() async {
    final colors = TravexScheme.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Se déconnecter ?',
          style: TextStyle(color: colors.text, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Vous pourrez vous reconnecter à tout moment pour retrouver vos commandes et favoris.',
          style: TextStyle(color: colors.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TravexColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    await AuthentificationCtrl().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.loginRoute,
      (route) => false,
    );
  }

  void _open(String route) {
    Navigator.of(context).pushNamed(route);
  }

  Future<void> _openSeller() async {
    final changed = await Navigator.of(context).pushNamed(Routes.becomeSellerRoute);
    if (changed == true && mounted) await _loadSeller();
  }

  void _soon(String label) {
    AppToast.show(context, message: '$label — bientôt disponible');
  }

  String? get _avatarUrl {
    final user = _storage.read(StockageKeys.userKey);
    if (user is! Map) return null;
    final raw = user['avatar_url'] ?? user['avatar'];
    return ProfileCtrl.mediaUrl(raw?.toString());
  }

  Future<void> _openEditor() async {
    await Navigator.of(context).pushNamed(Routes.editProfileRoute);
    if (_isLoggedIn) await ProfileCtrl().show(refresh: true);
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    if (_isLoggedIn) {
      await ProfileCtrl().show(refresh: true);
      await _loadSeller(refresh: true);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const headerGreen = Color(0xFF1E1B4B);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: TravexScheme.of(context).canvas,
        body: TravexPullRefresh(
          dark: true,
          top: MediaQuery.paddingOf(context).top + 64,
          onRefresh: _refresh,
          child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: headerGreen,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              title: const Text(
                'Compte',
                style: TextStyle(
                  color: TravexColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _HeaderIconButton(
                    icon: Icons.settings_rounded,
                    onTap: () => _soon('Paramètres'),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(child: _ProfileHeader(
              name: _displayName,
              contact: _contact,
              intentLabel: _intentLabel,
              sellerMark: _sellerMark,
              avatarUrl: _avatarUrl,
              isLoggedIn: _isLoggedIn,
              onEdit: _openEditor,
              onOrders: () => _soon('Commandes'),
              onTracking: () => _soon('Suivi'),
              onInterests: () => _open(Routes.interestsRoute),
            )),
            SliverToBoxAdapter(
              child: ColoredBox(
                color: TravexScheme.of(context).canvas,
                child: Column(
                  children: [
                    if (_isLoggedIn) ...[
                    const SizedBox(height: 24),
                    _SectionTitle(title: 'Mon activité'),
                    const SizedBox(height: 10),
                    _MenuGroup(
                      items: [
                        _MenuItemData(
                          icon: Icons.receipt_long_rounded,
                          title: 'Commandes & livraisons',
                          subtitle: 'Suivi, retours, litiges',
                          onTap: () => _soon('Commandes'),
                        ),
                        _MenuItemData(
                          icon: Icons.favorite_rounded,
                          title: 'Favoris',
                          subtitle: 'Produits sauvegardés',
                          onTap: () => _open(Routes.favoritesRoute),
                          iconColor: TravexColors.error,
                        ),
                        _MenuItemData(
                          icon: Icons.chat_bubble_rounded,
                          title: 'Messages',
                          subtitle: 'Vos échanges',
                          onTap: () => _open(Routes.chatConversationsRoute),
                        ),
                      ],
                    ),
                    if (_seller != null) ...[
                      const SizedBox(height: 18),
                      _SectionTitle(title: 'Vente'),
                      const SizedBox(height: 10),
                      _MenuGroup(
                        items: [
                          _MenuItemData(
                            icon: Icons.badge_rounded,
                            title: 'Profil vendeur',
                            subtitle: _seller!.verificationLabel,
                            onTap: _openSeller,
                          ),
                          _MenuItemData(
                            icon: Icons.storefront_rounded,
                            title: 'Mes boutiques',
                            subtitle: _seller!.canCreateShop
                                ? 'Créer, modifier et retirer vos boutiques'
                                : 'Liste disponible. La création attend l’approbation',
                            onTap: () => _open(Routes.shopsRoute),
                          ),
                          _MenuItemData(
                            icon: Icons.inventory_2_rounded,
                            title: 'Ventes',
                            subtitle: 'Produits, photos et variantes',
                            onTap: () => _open(Routes.productsRoute),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    _SectionTitle(title: 'Compte'),
                    const SizedBox(height: 10),
                    _MenuGroup(
                      items: [
                        if (_seller == null)
                          _MenuItemData(
                            icon: Icons.storefront_outlined,
                            title: 'Devenir vendeur',
                            subtitle: 'Ouvrez votre profil vendeur en trois étapes',
                            onTap: _openSeller,
                          ),
                        _MenuItemData(
                          icon: Icons.interests_rounded,
                          title: 'Centres d’intérêt',
                          subtitle: 'Ce que vous voulez voir sur Travex',
                          onTap: () => _open(Routes.interestsRoute),
                        ),
                        _MenuItemData(
                          icon: Icons.location_on_rounded,
                          title: 'Adresses',
                          subtitle: 'Livraison de vos commandes',
                          onTap: () => _open(Routes.addressesRoute),
                        ),
                        _MenuItemData(
                          icon: Icons.payments_rounded,
                          title: 'Paiements',
                          subtitle: 'Cartes, Mobile Money, devises',
                          onTap: () => _soon('Paiements'),
                        ),
                        _darkModeItem(context),
                        _MenuItemData(
                          icon: Icons.notifications_rounded,
                          title: 'Notifications',
                          subtitle: 'Alertes commandes et promos',
                          onTap: () => _open(Routes.notificationPageRoute),
                        ),
                        _MenuItemData(
                          icon: Icons.shield_rounded,
                          title: 'Sécurité & KYC',
                          subtitle: 'Vérification et confidentialité',
                          onTap: () => _soon('Sécurité'),
                        ),
                      ],
                    ),
                    ] else ...[
                    const SizedBox(height: 18),
                    _MenuGroup(
                      items: [
                        _darkModeItem(context),
                      ],
                    ),
                    ],
                    const SizedBox(height: 18),
                    _SectionTitle(title: 'Aide'),
                    const SizedBox(height: 10),
                    _MenuGroup(
                      items: [
                        _MenuItemData(
                          icon: Icons.help_center_rounded,
                          title: 'Centre d’aide',
                          subtitle: 'FAQ et assistance Travex',
                          onTap: () => _open(Routes.helpSupportRoute),
                        ),
                        _MenuItemData(
                          icon: Icons.info_rounded,
                          title: 'À propos',
                          subtitle: 'Version 1.0.0',
                          onTap: () => _soon('À propos'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _isLoggedIn
                          ? OutlinedButton.icon(
                              onPressed: _logout,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: TravexColors.error,
                                side: const BorderSide(color: Color(0xFFFECACA)),
                                minimumSize: const Size.fromHeight(52),
                              ),
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Se déconnecter'),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FilledButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(Routes.loginRoute),
                                  child: const Text('Se connecter'),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(Routes.registerRoute),
                                  child: const Text('Créer un compte'),
                                ),
                              ],
                            ),
                    ),
                    SizedBox(
                      height: 36 + travexDockScrollInset(context),
                    ),
                  ],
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

class _SellerMark extends StatelessWidget {
  final String status;

  const _SellerMark({required this.status});

  @override
  Widget build(BuildContext context) {
    final approved = status == 'approved';
    final rejected = status == 'rejected';
    final label = approved
        ? 'Vendeur approuvé'
        : rejected
            ? 'Vendeur refusé'
            : 'Vendeur en attente';
    final background = approved
        ? const Color(0xFFD1FAE5)
        : rejected
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFFEF3C7);
    final foreground = approved
        ? const Color(0xFF166534)
        : rejected
            ? TravexColors.error
            : const Color(0xFF92400E);
    final icon = approved
        ? Icons.verified_rounded
        : rejected
            ? Icons.cancel_rounded
            : Icons.hourglass_top_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String contact;
  final String? intentLabel;
  final String? sellerMark;
  final String? avatarUrl;
  final bool isLoggedIn;
  final VoidCallback onEdit;
  final VoidCallback onOrders;
  final VoidCallback onTracking;
  final VoidCallback onInterests;

  const _ProfileHeader({
    required this.name,
    required this.contact,
    required this.intentLabel,
    this.sellerMark,
    this.avatarUrl,
    required this.isLoggedIn,
    required this.onEdit,
    required this.onOrders,
    required this.onTracking,
    required this.onInterests,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final list = parts.toList();
    if (list.isEmpty) return 'T';
    if (list.length == 1) return list.first[0].toUpperCase();
    return (list[0][0] + list[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 8, 20, 22),
      decoration: const BoxDecoration(
        gradient: TravexColors.gradientSplash,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: TravexColors.gradientBrand,
                      border: Border.all(color: TravexColors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: TravexColors.primary.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: avatarUrl == null
                        ? Text(
                            _initials,
                            style: const TextStyle(
                              color: TravexColors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 26,
                            ),
                          )
                        : OfflineNetworkImage(
                            imageUrl: avatarUrl!,
                            width: 78,
                            height: 78,
                            errorWidget: (_, __, ___) => Text(
                              _initials,
                              style: const TextStyle(
                                color: TravexColors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 26,
                              ),
                            ),
                          ),
                  ),
                  if (isLoggedIn)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Material(
                        color: TravexColors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onEdit,
                          child: const SizedBox(
                            width: 30,
                            height: 30,
                            child: Icon(
                              Icons.edit_rounded,
                              size: 16,
                              color: TravexColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: TravexColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contact,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFC7D2FE),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (sellerMark != null) ...[
                      const SizedBox(height: 10),
                      _SellerMark(status: sellerMark!),
                    ],
                    if (intentLabel != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: TravexColors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: TravexColors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          intentLabel!,
                          style: const TextStyle(
                            color: TravexColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (isLoggedIn) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _GreenShortcut(
                    icon: Icons.receipt_long_rounded,
                    label: 'Commandes',
                    onTap: onOrders,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GreenShortcut(
                    icon: Icons.local_shipping_rounded,
                    label: 'Suivi',
                    onTap: onTracking,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GreenShortcut(
                    icon: Icons.interests_rounded,
                    label: 'Intérêts',
                    onTap: onInterests,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TravexColors.white.withValues(alpha: 0.12),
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

class _GreenShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GreenShortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: TravexColors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: TravexColors.white.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Icon(icon, color: TravexColors.white, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: TravexColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: TravexScheme.of(context).text,
        ),
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;

  const _MenuItemData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.toggle,
    this.onToggle,
  });
}

class _MenuGroup extends StatelessWidget {
  final List<_MenuItemData> items;

  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.line.withValues(alpha: 0.8)),
        ),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              _MenuTile(item: items[i], index: i),
              if (i != items.length - 1)
                const Divider(height: 1, indent: 64),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final _MenuItemData item;
  final int index;

  const _MenuTile({required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final color = item.iconColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? TravexColors.primary
            : TravexColors.primaryDark);

    return PressableScale(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(item.icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (item.toggle != null)
              Switch(
                value: item.toggle!,
                onChanged: item.onToggle,
                activeThumbColor: TravexColors.white,
                activeTrackColor: TravexColors.primary,
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: colors.muted,
              ),
          ],
        ),
      ),
    ).animate(delay: (30 * index).ms).fadeIn(duration: 250.ms);
  }
}
