import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/AuthentificationCtrl.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/auth/contact_identifiant_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _contactCtrl = TextEditingController();
  final _auth = AuthentificationCtrl();
  late Map<String, String> _country;
  bool _isPhone = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _country = defaultCountryCode();
  }

  @override
  void dispose() {
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final contact = _contactCtrl.text.trim();
    if (contact.isEmpty) {
      _toast('Indiquez un e-mail ou un numéro.', kind: AppToastKind.warning);
      return;
    }
    if (_isPhone && contact.length < 8) {
      _toast('Numéro de téléphone invalide.', kind: AppToastKind.warning);
      return;
    }
    if (!_isPhone && !contact.contains('@')) {
      _toast('Adresse e-mail invalide.', kind: AppToastKind.warning);
      return;
    }

    final identifier = buildLoginIdentifiant(
      contactTrimmed: contact,
      countryCode: _country['code'] ?? '+243',
      isPhone: _isPhone,
    );

    setState(() => _loading = true);
    final result = await _auth.forgotPassword(identifier: identifier);
    if (!mounted) return;
    setState(() => _loading = false);
    _toast(
      result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      Navigator.of(context).maybePop();
    }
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
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    const Text(
                      'Mot de passe oublié',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: TravexColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Indiquez l’e-mail ou le téléphone du compte. Nous enverrons la demande de réinitialisation.',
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
                    const SizedBox(height: 20),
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
                            : const Text('Envoyer'),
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
