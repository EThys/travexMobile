import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/AuthentificationCtrl.dart';
import 'package:travex/screens/auth/InterestsPage.dart';
import 'package:travex/screens/auth/LanguagePage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/utils/local_phone_formatter.dart';
import 'package:travex/utils/login_route_args.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/auth/country_code_picker.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _pageController = PageController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _auth = AuthentificationCtrl();

  int _step = 0;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  late Map<String, String> _country;

  static const _totalSteps = 6;
  String _language = 'fr';

  @override
  void initState() {
    super.initState();
    _country = defaultCountryCode();
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _passwordCtrl,
      _confirmCtrl,
    ]) {
      c.addListener(_refresh);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _passwordCtrl,
      _confirmCtrl,
    ]) {
      c.removeListener(_refresh);
      c.dispose();
    }
    _pageController.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  double get _progress => (_step + 1) / _totalSteps;

  bool get _nameReady =>
      _firstNameCtrl.text.trim().isNotEmpty &&
      _lastNameCtrl.text.trim().isNotEmpty;

  bool get _phoneReady => _phoneCtrl.text.trim().length >= 8;

  bool get _emailReady => _looksLikeEmail(_emailCtrl.text.trim());

  bool get _passwordReady =>
      AuthentificationCtrl.passwordIssue(_passwordCtrl.text) == null &&
      _passwordCtrl.text == _confirmCtrl.text;

  bool _stepReady(int step) {
    switch (step) {
      case 0:
        return _nameReady;
      case 1:
        return _phoneReady;
      case 2:
        return _emailReady;
      case 5:
        return _passwordReady;
      default:
        return true;
    }
  }

  void _goTo(int step) {
    setState(() => _step = step);
    _pageController
        .animateToPage(
          step,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        )
        .then((_) => _focusStep(step));
  }

  void _focusStep(int step) {
    if (!mounted) return;
    switch (step) {
      case 0:
        _nameFocus.requestFocus();
      case 1:
        _phoneFocus.requestFocus();
      case 2:
        _emailFocus.requestFocus();
      case 5:
        _passwordFocus.requestFocus();
    }
  }

  void _next() {
    if (!_stepReady(_step)) return;
    if (_step < 3) _goTo(_step + 1);
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    Navigator.of(context).maybePop();
  }

  bool _looksLikeEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);

  void _toast(String msg, {AppToastKind kind = AppToastKind.error}) {
    AppToast.show(context, message: msg, kind: kind);
  }

  Future<void> _finishRegistration() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_passwordReady || _loading) return;
    final email = _emailCtrl.text.trim().toLowerCase();
    final phone = buildLoginIdentifiant(
      contactTrimmed: _phoneCtrl.text.trim(),
      countryCode: _country['code'] ?? '+243',
      isPhone: true,
    );

    setState(() => _loading = true);
    final created = await _auth.register(
      name: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: email,
      phone: phone,
      password: _passwordCtrl.text,
      passwordConfirmation: _confirmCtrl.text,
    );
    if (!mounted) return;
    if (!created.success) {
      setState(() => _loading = false);
      _toast(created.message);
      return;
    }

    final session = await _auth.login(
      identifier: email,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!session.success) {
      _toast(session.message);
      Navigator.of(context).pushReplacementNamed(
        Routes.loginRoute,
        arguments: LoginRouteArgs(contact: email, isPhone: false),
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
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
                    _XStep(
                      title: 'Quel est votre nom ?',
                      subtitle:
                          'C’est ainsi que les autres vous verront sur Travex.',
                      primaryLabel: 'Suivant',
                      enabled: _nameReady,
                      onPrimary: _next,
                      secondary: TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushReplacementNamed(Routes.loginRoute),
                        child: const Text('J’ai déjà un compte'),
                      ),
                      child: Column(
                        children: [
                          _LineField(
                            controller: _firstNameCtrl,
                            focusNode: _nameFocus,
                            hint: 'Prénom',
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 8),
                          _LineField(
                            controller: _lastNameCtrl,
                            hint: 'Nom',
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _next(),
                          ),
                        ],
                      ),
                    ),
                    _XStep(
                      title: 'Ajoutez votre téléphone',
                      subtitle:
                          'Un numéro réel, avec l’indicatif de votre pays.',
                      primaryLabel: 'Suivant',
                      enabled: _phoneReady,
                      onPrimary: _next,
                      child: IntrinsicHeight(
                        child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CountryCodePicker(
                            selected: _country,
                            onChanged: (c) => setState(() => _country = c),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LineField(
                              controller: _phoneCtrl,
                              focusNode: _phoneFocus,
                              hint: 'Numéro',
                              keyboardType: TextInputType.phone,
                              inputFormatters: const [
                                LocalPhoneInputFormatter(),
                              ],
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _next(),
                            ),
                          ),
                        ],
                        ),
                      ),
                    ),
                    _XStep(
                      title: 'Ajoutez votre e-mail',
                      subtitle:
                          'Vous pourrez aussi vous connecter avec cette adresse.',
                      primaryLabel: 'Suivant',
                      enabled: _emailReady,
                      onPrimary: _next,
                      child: _LineField(
                        controller: _emailCtrl,
                        focusNode: _emailFocus,
                        hint: 'vous@email.com',
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _next(),
                      ),
                    ),
                    LanguagePage(
                      selectedCode: _language,
                      onSelected: (code) => setState(() => _language = code),
                      onContinue: () => _goTo(4),
                    ),
                    InterestsPage(
                      asStandalone: false,
                      onCompleted: () => _goTo(5),
                    ),
                    _XStep(
                      title: 'Choisissez un mot de passe',
                      subtitle: 'Huit caractères minimum, et un peu de variété.',
                      primaryLabel: 'S’inscrire',
                      enabled: _passwordReady && !_loading,
                      loading: _loading,
                      onPrimary: _finishRegistration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LineField(
                            controller: _passwordCtrl,
                            focusNode: _passwordFocus,
                            hint: 'Mot de passe',
                            obscureText: _obscure,
                            textInputAction: TextInputAction.next,
                            suffix: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: TravexColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _LineField(
                            controller: _confirmCtrl,
                            hint: 'Confirmer',
                            obscureText: _obscureConfirm,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _finishRegistration(),
                            suffix: IconButton(
                              onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: TravexColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          _Rule(
                            label: '8 caractères',
                            ok: _passwordCtrl.text.length >= 8,
                          ),
                          _Rule(
                            label: 'Une majuscule et une minuscule',
                            ok: RegExp(r'[A-Z]').hasMatch(_passwordCtrl.text) &&
                                RegExp(r'[a-z]').hasMatch(_passwordCtrl.text),
                          ),
                          _Rule(
                            label: 'Un chiffre',
                            ok: RegExp(r'[0-9]').hasMatch(_passwordCtrl.text),
                          ),
                          _Rule(
                            label: 'Un symbole',
                            ok: RegExp(r'[^A-Za-z0-9]')
                                .hasMatch(_passwordCtrl.text),
                          ),
                          _Rule(
                            label: 'Les deux mots de passe correspondent',
                            ok: _confirmCtrl.text.isNotEmpty &&
                                _passwordCtrl.text == _confirmCtrl.text,
                          ),
                        ],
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

class _XStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;
  final Widget? secondary;

  const _XStep({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.primaryLabel,
    required this.enabled,
    required this.onPrimary,
    this.loading = false,
    this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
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
          if (secondary != null) ...[
            const SizedBox(height: 4),
            Center(child: secondary!),
          ],
        ],
      ),
    );
  }
}

class _LineField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final bool obscureText;
  final bool autocorrect;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  const _LineField({
    required this.controller,
    required this.hint,
    this.focusNode,
    this.obscureText = false,
    this.autocorrect = true,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.inputFormatters,
    this.suffix,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      autocorrect: autocorrect,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onSubmitted: onSubmitted,
      style: TravexTypography.style(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      cursorColor: TravexColors.primaryDark,
      decoration: InputDecoration(
        hintText: hint,
        filled: false,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        suffixIcon: suffix,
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

class _Rule extends StatelessWidget {
  final String label;
  final bool ok;

  const _Rule({required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 18,
            color: ok ? TravexColors.success : TravexColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TravexTypography.style(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ok ? TravexColors.textMain : TravexColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
