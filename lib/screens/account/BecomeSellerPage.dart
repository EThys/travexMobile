import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/auth/country_code_picker.dart';

/// Création ou modification du profil vendeur, en trois étapes.
///
/// Le compte reste un utilisateur tant que ce profil n'existe pas.
class BecomeSellerPage extends StatefulWidget {
  const BecomeSellerPage({super.key});

  @override
  State<BecomeSellerPage> createState() => _BecomeSellerPageState();
}

class _BecomeSellerPageState extends State<BecomeSellerPage> {
  final _pageController = PageController();
  final _seller = SellerProfileCtrl();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();

  static const _types = <String>[
    'Particulier',
    'Commerçant',
    'Entreprise',
  ];

  SellerProfileModel? _existing;
  String? _type;
  Map<String, String> _country = defaultCountryCode();
  int _step = 0;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final controller in [_nameCtrl, _phoneCtrl, _aboutCtrl]) {
      controller.addListener(_refresh);
    }
    _load();
  }

  @override
  void dispose() {
    for (final controller in [_nameCtrl, _phoneCtrl, _aboutCtrl]) {
      controller.removeListener(_refresh);
    }
    _pageController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get _editing => _existing != null;

  double get _progress => (_step + 1) / 3;

  bool get _nameReady => _nameCtrl.text.trim().isNotEmpty;

  bool get _phoneReady {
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final current = await _seller.show();
    final user = await ProfileCtrl().localUser();
    if (!mounted) return;
    if (!current.success && current.message == 'Connectez-vous pour devenir vendeur.') {
      setState(() {
        _loading = false;
        _error = current.message;
      });
      return;
    }
    final profile = current.profile;
    _existing = profile;
    final storedPhone = profile?.phoneContact ?? user?.phone;
    final phone = splitStoredPhone(storedPhone);
    _country = phone.country;
    _phoneCtrl.text = phone.local;
    if (profile != null) {
      _nameCtrl.text = profile.displayName;
      _aboutCtrl.text = profile.description ?? '';
      _type = profile.sellerType;
    } else if (user != null) {
      _nameCtrl.text = user.fullName;
    }
    setState(() => _loading = false);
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

  Future<void> _pickType() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TravexColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 8),
            for (final type in _types)
              ListTile(
                title: Text(
                  type,
                  style: TravexTypography.style(fontWeight: FontWeight.w700),
                ),
                trailing: _type == type
                    ? const Icon(Icons.check_rounded, color: TravexColors.primary)
                    : null,
                onTap: () => Navigator.pop(ctx, type),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _type = picked);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_saving || !_nameReady) return;
    setState(() => _saving = true);
    final payload = {
      'display_name': _nameCtrl.text.trim(),
      'seller_type': _type,
      'phone_contact': _phonePayload,
      'description': _emptyToNull(_aboutCtrl.text),
    };
    final result = _editing
        ? await _seller.update(payload)
        : await _seller.create(payload);
    if (!mounted) return;
    setState(() => _saving = false);
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) Navigator.of(context).pop(true);
  }

  String? _emptyToNull(String raw) {
    final value = raw.trim();
    return value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    final primary = _editing ? 'Enregistrer' : 'Devenir vendeur';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          bottom: false,
          child: _loading
              ? const FormShimmer(lines: 4)
              : _error != null
                  ? _SellerError(message: _error!, onRetry: _load)
                  : Column(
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
                              _SellerStep(
                                title: 'Votre nom de vendeur',
                                subtitle: 'C’est le nom que les acheteurs verront. Votre compte utilisateur ne change pas.',
                                primaryLabel: 'Suivant',
                                enabled: _nameReady,
                                onPrimary: () => _goTo(1),
                                child: Column(
                                  children: [
                                    _SellerLine(
                                      controller: _nameCtrl,
                                      hint: 'Nom affiché',
                                      textCapitalization: TextCapitalization.words,
                                      textInputAction: TextInputAction.next,
                                    ),
                                    const SizedBox(height: 8),
                                    _SellerChoice(
                                      label: 'Type de vendeur',
                                      value: _type,
                                      placeholder: 'Particulier, commerçant ou entreprise',
                                      onTap: _pickType,
                                    ),
                                  ],
                                ),
                              ),
                              _SellerStep(
                                title: 'Comment vous joindre',
                                subtitle: 'Un numéro pour les acheteurs. Vous pouvez le laisser vide.',
                                primaryLabel: 'Suivant',
                                enabled: _phoneReady,
                                onPrimary: () => _goTo(2),
                                child: DialPhoneField(
                                  controller: _phoneCtrl,
                                  country: _country,
                                  onCountry: (country) => setState(() => _country = country),
                                ),
                              ),
                              _SellerStep(
                                title: 'Présentez votre activité',
                                subtitle: _editing
                                    ? 'Statut : ${_existing!.verificationLabel}. Une boutique ne s’ouvre qu’une fois le profil approuvé.'
                                    : 'Quelques mots suffisent. Après l’envoi, le profil reste en attente d’approbation.',
                                primaryLabel: primary,
                                enabled: _nameReady && !_saving,
                                loading: _saving,
                                onPrimary: _save,
                                child: _SellerLine(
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

class _SellerStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;

  const _SellerStep({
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

class _SellerLine extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final int maxLines;

  const _SellerLine({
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

class _SellerChoice extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  const _SellerChoice({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final filled = value != null && value!.trim().isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: TravexColors.border, width: 1.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TravexTypography.style(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TravexColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    filled ? value! : placeholder,
                    style: TravexTypography.style(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: filled ? TravexColors.textMain : const Color(0xFFB0B6C0),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: TravexColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _SellerError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SellerError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TravexTypography.style(color: TravexColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
