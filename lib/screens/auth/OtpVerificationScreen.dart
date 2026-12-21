import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:travex/controllers/AuthentificationCtrl.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/login_route_args.dart';
import 'package:travex/utils/otp_route_args.dart';
import 'package:travex/widgets/app/app_toast.dart';

class OtpVerificationScreen extends StatefulWidget {
  final OtpRouteArgs args;

  const OtpVerificationScreen({super.key, required this.args});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const _codeLength = 6;
  static const _resendSeconds = 60;

  final _pinCtrl = TextEditingController();
  final _pinFocus = FocusNode();
  final _auth = AuthentificationCtrl();

  bool _verifying = false;
  bool _resending = false;
  bool _hasError = false;
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinCtrl.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
        return;
      }
      setState(() => _secondsLeft -= 1);
    });
  }

  String get _maskedPhone {
    final phone = widget.args.phone.trim();
    if (phone.length < 6) return phone;
    final visible = phone.substring(phone.length - 2);
    return '${phone.substring(0, phone.length - 6)}••••$visible';
  }

  Future<void> _verify(String code) async {
    if (_verifying || code.length != _codeLength) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _verifying = true;
      _hasError = false;
    });

    final verified = await _auth.verifyPhone(
      phone: widget.args.phone,
      code: code,
    );
    if (!mounted) return;
    if (!verified.success) {
      setState(() {
        _verifying = false;
        _hasError = true;
      });
      _pinCtrl.clear();
      _pinFocus.requestFocus();
      _toast(verified.message);
      return;
    }

    final session = await _auth.login(
      identifier: widget.args.email,
      password: widget.args.password,
    );
    if (!mounted) return;
    setState(() => _verifying = false);
    if (!session.success) {
      _toast(session.message);
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.loginRoute,
        (_) => false,
        arguments: LoginRouteArgs(
          contact: widget.args.email,
          isPhone: false,
        ),
      );
      return;
    }

    _toast(verified.message, kind: AppToastKind.success);
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.bottomPageRoute,
      (_) => false,
    );
  }

  Future<void> _resend() async {
    if (_resending || _secondsLeft > 0) return;
    setState(() => _resending = true);
    final result = await _auth.resendPhoneOtp(phone: widget.args.phone);
    if (!mounted) return;
    setState(() => _resending = false);
    if (!result.success) {
      _toast(result.message);
      return;
    }
    _pinCtrl.clear();
    _hasError = false;
    _startCooldown();
    _pinFocus.requestFocus();
    _toast(result.message, kind: AppToastKind.success);
  }

  void _toast(String msg, {AppToastKind kind = AppToastKind.error}) {
    AppToast.show(context, message: msg, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: TravexTypography.style(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        color: TravexColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TravexColors.border),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      Routes.loginRoute,
                      (_) => false,
                      arguments: LoginRouteArgs(
                        contact: widget.args.email,
                        isPhone: false,
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  'Vérifiez votre numéro',
                  style: TravexTypography.style(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Un code à 6 chiffres a été envoyé au $_maskedPhone. Il expire dans 5 minutes.',
                  style: TravexTypography.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: TravexColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 36),
                Center(
                  child: Pinput(
                    length: _codeLength,
                    controller: _pinCtrl,
                    focusNode: _pinFocus,
                    enabled: !_verifying,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    defaultPinTheme: defaultTheme,
                    focusedPinTheme: defaultTheme.copyWith(
                      decoration: defaultTheme.decoration?.copyWith(
                        color: TravexColors.white,
                        border: Border.all(
                          color: TravexColors.primaryDark,
                          width: 1.6,
                        ),
                      ),
                    ),
                    submittedPinTheme: defaultTheme.copyWith(
                      decoration: defaultTheme.decoration?.copyWith(
                        color: TravexColors.white,
                        border: Border.all(color: TravexColors.primary),
                      ),
                    ),
                    errorPinTheme: defaultTheme.copyWith(
                      decoration: defaultTheme.decoration?.copyWith(
                        border: Border.all(color: TravexColors.error),
                      ),
                    ),
                    forceErrorState: _hasError,
                    hapticFeedbackType: HapticFeedbackType.lightImpact,
                    onChanged: (_) {
                      setState(() {
                        if (_hasError) _hasError = false;
                      });
                    },
                    onCompleted: _verify,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _verifying || _pinCtrl.text.length != _codeLength
                        ? null
                        : () => _verify(_pinCtrl.text),
                    child: _verifying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: TravexColors.white,
                            ),
                          )
                        : const Text('Vérifier'),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _secondsLeft == 0 && !_resending ? _resend : null,
                    child: Text(
                      _resending
                          ? 'Envoi du code…'
                          : _secondsLeft > 0
                              ? 'Renvoyer le code dans $_secondsLeft s'
                              : 'Renvoyer le code',
                    ),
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
