import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/AddressCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/models/user_address_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/auth/country_code_picker.dart';

class ShopFormArgs {
  final ShopModel? shop;
  final List<String> existingNames;

  const ShopFormArgs({this.shop, this.existingNames = const []});
}

/// Création ou modification d’une boutique, en trois étapes.
///
/// Champs prévus par l’API : nom, description, téléphone, adresse.
/// Le logo et la catégorie n’ont pas d’envoi de fichier ni de liste publique.
class ShopFormPage extends StatefulWidget {
  final ShopModel? shop;
  final List<String> existingNames;

  const ShopFormPage({
    super.key,
    this.shop,
    this.existingNames = const [],
  });

  @override
  State<ShopFormPage> createState() => _ShopFormPageState();
}

class _ShopFormPageState extends State<ShopFormPage> {
  final _pageController = PageController();
  final _shops = ShopCtrl();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();

  int _step = 0;
  bool _saving = false;
  Map<String, String> _country = defaultCountryCode();
  List<UserAddressModel> _savedAddresses = const [];

  bool get _editing => widget.shop != null;

  @override
  void initState() {
    super.initState();
    final shop = widget.shop;
    if (shop != null) {
      _nameCtrl.text = shop.name;
      final phone = splitStoredPhone(shop.phone);
      _country = phone.country;
      _phoneCtrl.text = phone.local;
      _addressCtrl.text = shop.address ?? '';
      _aboutCtrl.text = shop.description ?? '';
    }
    for (final controller in [_nameCtrl, _phoneCtrl, _addressCtrl, _aboutCtrl]) {
      controller.addListener(_refresh);
    }
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final result = await AddressCtrl().list();
    if (!mounted) return;
    setState(() {
      _savedAddresses = (result.data ?? [])
          .where((address) => !address.isRevoked && address.summary.trim().isNotEmpty)
          .toList();
    });
  }

  @override
  void dispose() {
    for (final controller in [_nameCtrl, _phoneCtrl, _addressCtrl, _aboutCtrl]) {
      controller.removeListener(_refresh);
    }
    _pageController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  double get _progress => (_step + 1) / 3;

  bool get _nameReady => _nameCtrl.text.trim().isNotEmpty;

  bool get _contactReady {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return true;
    return phone.replaceAll(RegExp(r'\D'), '').length >= 8;
  }

  String? get _phonePayload {
    final local = _phoneCtrl.text.trim();
    if (local.isEmpty) return null;
    return buildLoginIdentifiant(
      contactTrimmed: local,
      countryCode: _country['code'] ?? '+243',
      isPhone: true,
    );
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    Navigator.of(context).maybePop();
  }

  bool _nameTaken() {
    final name = _nameCtrl.text.trim().toLowerCase();
    final current = widget.shop?.name.trim().toLowerCase();
    return widget.existingNames.any((item) {
      final value = item.trim().toLowerCase();
      if (value.isEmpty || value == current) return false;
      return value == name;
    });
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_saving || !_nameReady || !_contactReady) return;
    if (_nameTaken()) {
      AppToast.show(
        context,
        message: 'Vous avez déjà une boutique avec ce nom.',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _saving = true);
    final payload = {
      'name': _nameCtrl.text.trim(),
      'description': _empty(_aboutCtrl.text),
      'phone': _phonePayload,
      'address': _addressPayload,
    };
    final result = _editing
        ? await _shops.update(widget.shop!.id, payload)
        : await _shops.create(payload);
    if (!mounted) return;
    setState(() => _saving = false);
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) Navigator.of(context).pop(true);
  }

  String? _empty(String raw) {
    final value = raw.trim();
    return value.isEmpty ? null : value;
  }

  String? get _addressPayload {
    final value = _addressCtrl.text.trim();
    if (value.isEmpty) return null;
    if (value.length <= 255) return value;
    return value.substring(0, 255);
  }

  Future<void> _pickSavedAddress() async {
    final picked = await showModalBottomSheet<UserAddressModel>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final height = (_savedAddresses.length * 76.0 + 88)
            .clamp(180.0, MediaQuery.sizeOf(ctx).height * 0.6);
        return SafeArea(
        child: SizedBox(
          height: height,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TravexColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Adresses enregistrées',
                style: TravexTypography.style(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: _savedAddresses.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final address = _savedAddresses[index];
                    final title = (address.label ?? '').trim().isEmpty
                        ? 'Adresse'
                        : address.label!.trim();
                    return ListTile(
                      title: Text(
                        title,
                        style: TravexTypography.style(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(address.summary),
                      onTap: () => Navigator.pop(ctx, address),
                    );
                  },
                ),
              ),
            ],
          ),
          ),
        ),
        );
      },
    );
    if (picked == null) return;
    _addressCtrl.text = picked.summary;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              LinearProgressIndicator(
                value: _progress,
                minHeight: 3,
                backgroundColor: TravexColors.surface,
                color: TravexColors.primaryDark,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _back,
                  icon: const Icon(Icons.arrow_back_rounded, size: 26),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _ShopStep(
                      title: 'Nom de la boutique',
                      subtitle: 'Chaque vendeur gère ses propres boutiques. Deux boutiques ne peuvent pas porter le même nom.',
                      primaryLabel: 'Suivant',
                      enabled: _nameReady,
                      onPrimary: () => _goTo(1),
                      child: _ShopLine(
                        controller: _nameCtrl,
                        hint: 'Nom',
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    _ShopStep(
                      title: 'Où vous trouver',
                      subtitle: 'Téléphone et adresse de la boutique. Les deux peuvent rester vides.',
                      primaryLabel: 'Suivant',
                      enabled: _contactReady,
                      onPrimary: () => _goTo(2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DialPhoneField(
                            controller: _phoneCtrl,
                            country: _country,
                            onCountry: (country) => setState(() => _country = country),
                          ),
                          _ShopLine(
                            controller: _addressCtrl,
                            hint: 'Adresse',
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                          ),
                          if (_savedAddresses.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: _pickSavedAddress,
                                child: const Text('Choisir une adresse enregistrée'),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _ShopStep(
                      title: 'Présentez la boutique',
                      subtitle: 'Ce texte apparaît avec la boutique. Vous pourrez le modifier plus tard.',
                      primaryLabel: _editing ? 'Enregistrer' : 'Créer la boutique',
                      enabled: _nameReady && _contactReady && !_saving,
                      loading: _saving,
                      onPrimary: _save,
                      child: _ShopLine(
                        controller: _aboutCtrl,
                        hint: 'Description',
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;

  const _ShopStep({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.primaryLabel,
    required this.enabled,
    required this.onPrimary,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, 8, 28, 16 + bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(child: SingleChildScrollView(child: child)),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: enabled ? onPrimary : null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFE7E9EE),
                disabledForegroundColor: TravexColors.textMuted,
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: TravexColors.white,
                      ),
                    )
                  : Text(primaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopLine extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final int maxLines;

  const _ShopLine({
    required this.controller,
    required this.hint,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      maxLines: maxLines,
      style: TravexTypography.style(fontSize: 18, fontWeight: FontWeight.w600),
      cursorColor: TravexColors.primaryDark,
      decoration: InputDecoration(
        hintText: hint,
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        hintStyle: TravexTypography.style(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFB0B6C0),
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: TravexColors.border),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: TravexColors.border, width: 1.2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: TravexColors.primaryDark, width: 2),
        ),
      ),
    );
  }
}
