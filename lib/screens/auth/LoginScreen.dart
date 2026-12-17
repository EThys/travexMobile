import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/AuthentificationCtrl.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/widgets/auth/contact_identifiant_field.dart';

class LoginScreen extends StatefulWidget {
  final String? prefillContact;
  final String? prefillCountryCode;
  final bool? prefillIsPhone;

  const LoginScreen({
    super.key,
    this.prefillContact,
    this.prefillCountryCode,
    this.prefillIsPhone,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _contactCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  late Map<String, String> _country;
  late bool _isPhone;
  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _country = uniqueCountryCodes.firstWhere(
      (c) => c['code'] == (widget.prefillCountryCode ?? '+243'),
      orElse: defaultCountryCode,
    );
    final prefill = widget.prefillContact;
    if (prefill != null && prefill.isNotEmpty) {
      final draft = interpretContact(prefill);
      final asPhone = widget.prefillIsPhone ?? draft.isPhone;
      _isPhone = asPhone;
      _contactCtrl.text = asPhone ? interpretContact(prefill).text : prefill;
    } else {
      _isPhone = false;
    }
  }

  @override
  void dispose() {
    _contactCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final contact = _contactCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (contact.isEmpty || password.isEmpty) {
      _toast('Vérifiez votre identifiant et votre mot de passe.', kind: AppToastKind.warning);
      return;
    }

    final identifier = buildLoginIdentifiant(
      contactTrimmed: contact,
      countryCode: _country['code'] ?? '+243',
      isPhone: _isPhone,
    );

    setState(() => _loading = true);
    final result = await AuthentificationCtrl().login(
      identifier: identifier,
      password: password,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      _toast(result.message, kind: AppToastKind.error);
      return;
    }
    Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
  }

  void _toast(String msg, {AppToastKind kind = AppToastKind.info}) {
    AppToast.show(context, message: msg, kind: kind);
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
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(Routes.registerRoute),
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    const Text(
                      'Travex',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        color: TravexColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Bon retour.',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: TravexColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Connectez-vous pour acheter, vendre et suivre vos commandes.',
                      style: TextStyle(
                        color: TravexColors.textMuted,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ContactIdentifiantField(
                      controller: _contactCtrl,
                      isPhone: _isPhone,
                      onPhoneChanged: (value) =>
                          setState(() => _isPhone = value),
                      country: _country,
                      onCountryChanged: (c) => setState(() => _country = c),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(Routes.forgotPasswordRoute),
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: TravexColors.white,
                                ),
                              )
                            : const Text('Se connecter'),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'ou',
                            style: TextStyle(
                              color: TravexColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(Routes.registerRoute),
                        child: const Text('Créer un compte Travex'),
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

