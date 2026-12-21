import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/controllers/AddressCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/CatalogCtrl.dart';
import 'package:travex/controllers/ProductCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/data/address_store.dart';
import 'package:travex/data/profile_store.dart';
import 'package:travex/data/seller_profile_store.dart';
import 'package:travex/data/catalog_store.dart';
import 'package:travex/data/product_store.dart';
import 'package:travex/data/shop_store.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/login_request_model.dart';
import 'package:travex/models/register_request_model.dart';
import 'package:travex/models/user_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/api_error_message.dart';
import 'package:travex/utils/requetes.dart';

/// Résultat d'une action d'authentification MovaGo.
class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });
}

/// Inscription, connexion, déconnexion et mot de passe oublié.
/// Les appels HTTP passent par [postData] / [getData] (`utils/requetes.dart`).
class AuthentificationCtrl {
  AuthentificationCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  static String? _cachedDeviceName;

  /// Nom réel de l’appareil, envoyé comme `device_name` à Sanctum.
  static Future<String> resolveDeviceName() async {
    final cached = _cachedDeviceName?.trim();
    if (cached != null && cached.isNotEmpty) return cached;

    final resolved = await _readDeviceName();
    _cachedDeviceName = resolved;
    return resolved;
  }

  String? get token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  UserModel? get currentUser {
    final raw = _storage.read(StockageKeys.userKey);
    final map = asMap(raw);
    if (map == null) return null;
    return UserModel.fromJson(map);
  }

  bool get isLoggedIn => token != null;

  /// Règle alignée sur le backend : 8 caractères, casse mixte, chiffre, symbole.
  static String? passwordIssue(String password) {
    if (password.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[a-z]').hasMatch(password)) {
      return 'Le mot de passe doit contenir une majuscule et une minuscule.';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Le mot de passe doit contenir au moins un chiffre.';
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Le mot de passe doit contenir au moins un symbole.';
    }
    return null;
  }

  Future<AuthResult> register({
    required String name,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final issue = passwordIssue(password);
    if (issue != null) {
      return AuthResult(success: false, message: issue);
    }
    if (password != passwordConfirmation) {
      return const AuthResult(
        success: false,
        message: 'La confirmation du mot de passe ne correspond pas.',
      );
    }

    final payload = RegisterRequestModel(
      name: name.trim(),
      lastName: lastName.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    final response = await postData(Routes.apiAuthRegister, payload.toJson());
    if (!response.status) {
      return AuthResult(success: false, message: _message(response));
    }

    return AuthResult(
      success: true,
      message: _successMessage(response, 'Votre compte MovaGo a été créé.'),
      user: _userFrom(response.data),
    );
  }

  Future<AuthResult> verifyPhone({
    required String phone,
    required String code,
  }) async {
    final response = await postData(Routes.apiAuthVerifyPhone, {
      'phone': phone.trim(),
      'code': code.trim(),
    });
    if (!response.status) {
      return AuthResult(success: false, message: _message(response));
    }
    return AuthResult(
      success: true,
      message: _successMessage(
        response,
        'Votre numéro de téléphone a été vérifié.',
      ),
      user: _userFrom(response.data),
    );
  }

  Future<AuthResult> resendPhoneOtp({required String phone}) async {
    final response = await postData(Routes.apiAuthResendOtp, {
      'phone': phone.trim(),
    });
    if (!response.status) {
      return AuthResult(success: false, message: _message(response));
    }
    return AuthResult(
      success: true,
      message: _successMessage(
        response,
        'Si ce numéro correspond à un compte non vérifié, un nouveau code sera envoyé.',
      ),
    );
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    final id = identifier.trim();
    final payload = LoginRequestModel(
      identifier: id.contains('@') ? id.toLowerCase() : id,
      password: password,
      deviceName: await resolveDeviceName(),
    );

    final response = await postData(Routes.apiAuthLogin, payload.toJson());
    if (!response.status) {
      return AuthResult(
        success: false,
        message: _message(response, loginContext: true),
      );
    }

    final sessionToken = _tokenFrom(response.data);
    final user = _userFrom(response.data);
    if (sessionToken == null || user == null) {
      return const AuthResult(
        success: false,
        message: 'La connexion a réussi, mais la session est incomplète.',
      );
    }

    await _persistSession(sessionToken, user);
    unawaited(AddressCtrl().countries(refresh: true));
    unawaited(AddressCtrl().list(refresh: true));
    unawaited(ProfileCtrl().show(refresh: true));
    unawaited(SellerProfileCtrl().show(refresh: true));
    unawaited(ShopCtrl().list(refresh: true));
    unawaited(ProductCtrl().list(refresh: true));
    unawaited(CatalogCtrl().categories(refresh: true));
    unawaited(CatalogCtrl().currencies(refresh: true));
    return AuthResult(
      success: true,
      message: _successMessage(response, 'Connexion réussie.'),
      user: user,
      token: sessionToken,
    );
  }

  Future<AuthResult> logout() async {
    final current = token;
    if (current != null) {
      await postData(Routes.apiAuthLogout, const {}, token: current);
    }
    await _clearSession();
    return const AuthResult(
      success: true,
      message: 'Vous êtes déconnecté.',
    );
  }

  Future<AuthResult> me() async {
    final current = token;
    if (current == null) {
      return const AuthResult(
        success: false,
        message: 'Aucun compte connecté.',
      );
    }

    final body = await getData(Routes.apiAuthMe, token: current);
    final map = asMap(body);
    if (map == null) {
      final cached = currentUser;
      if (cached != null) {
        return AuthResult(
          success: true,
          message: 'Compte enregistré sur cet appareil.',
          user: cached,
          token: current,
        );
      }
    }
    if (map == null || map['success'] == false) {
      return AuthResult(
        success: false,
        message: map?['message']?.toString().trim().isNotEmpty == true
            ? map!['message'].toString()
            : 'Impossible de récupérer votre compte.',
      );
    }

    final user = _userFrom(map);
    if (user == null) {
      return const AuthResult(
        success: false,
        message: 'Profil utilisateur introuvable.',
      );
    }
    await _storage.write(StockageKeys.userKey, user.toJson());
    await ProfileStore.instance.save(user);
    return AuthResult(
      success: true,
      message: map['message']?.toString().trim().isNotEmpty == true
          ? map['message'].toString()
          : 'Compte récupéré.',
      user: user,
      token: current,
    );
  }

  Future<AuthResult> forgotPassword({required String identifier}) async {
    final response = await postData(Routes.apiAuthForgotPassword, {
      'identifier': identifier.trim(),
    });
    if (!response.status) {
      return AuthResult(success: false, message: _message(response));
    }
    return AuthResult(
      success: true,
      message: _successMessage(
        response,
        'Si ce compte existe, un lien de réinitialisation a été envoyé.',
      ),
    );
  }

  Future<AuthResult> resetPassword({
    required String identifier,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final issue = passwordIssue(password);
    if (issue != null) {
      return AuthResult(success: false, message: issue);
    }
    final response = await postData(Routes.apiAuthResetPassword, {
      'identifier': identifier.trim(),
      'token': token.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    if (!response.status) {
      return AuthResult(success: false, message: _message(response));
    }
    return AuthResult(
      success: true,
      message: _successMessage(response, 'Mot de passe mis à jour.'),
    );
  }

  static Future<String> _readDeviceName() async {
    try {
      final plugin = DeviceInfoPlugin();
      if (kIsWeb) {
        final web = await plugin.webBrowserInfo;
        final browser = web.browserName.name;
        return _clipDevice('Travex $browser');
      }

      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final info = await plugin.androidInfo;
          final label = '${info.manufacturer} ${info.model}'.trim();
          return _clipDevice(label.isEmpty ? 'Travex Android' : label);
        case TargetPlatform.iOS:
          final info = await plugin.iosInfo;
          final label = info.name.trim().isNotEmpty ? info.name.trim() : info.model;
          return _clipDevice(label.isEmpty ? 'Travex iOS' : label);
        case TargetPlatform.windows:
          final info = await plugin.windowsInfo;
          return _clipDevice(info.computerName);
        case TargetPlatform.macOS:
          final info = await plugin.macOsInfo;
          return _clipDevice(info.computerName);
        case TargetPlatform.linux:
          final info = await plugin.linuxInfo;
          final label = info.prettyName.trim().isNotEmpty
              ? info.prettyName.trim()
              : info.name;
          return _clipDevice(label);
        default:
          return 'Travex';
      }
    } catch (_) {
      return 'Travex';
    }
  }

  static String _clipDevice(String value) {
    final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return 'Travex';
    if (clean.length <= 100) return clean;
    return clean.substring(0, 100);
  }

  Future<void> _persistSession(String sessionToken, UserModel user) async {
    await _storage.write(StockageKeys.tokenKey, sessionToken);
    await _storage.write(StockageKeys.userKey, user.toJson());
    await ProfileStore.instance.save(user);
    await _storage.remove('pending_register_name');
    await _storage.remove('pending_register_contact');
  }

  Future<void> _clearSession() async {
    await _storage.remove(StockageKeys.tokenKey);
    await _storage.remove(StockageKeys.refreshTokenKey);
    await _storage.remove(StockageKeys.userKey);
    await ProfileStore.instance.clear();
    await AddressStore.instance.clear();
    await SellerProfileStore.instance.clear();
    await ShopStore.instance.clear();
    await ProductStore.instance.clear();
    await CatalogStore.instance.clear();
    await _storage.remove('pending_register_name');
    await _storage.remove('pending_register_contact');
  }

  UserModel? _userFrom(dynamic body) {
    final root = asMap(body);
    if (root == null) return null;
    final data = asMap(root['data']);
    final user = asMap(data?['user']) ?? asMap(root['user']);
    if (user == null) return null;
    return UserModel.fromJson(user);
  }

  String? _tokenFrom(dynamic body) {
    final root = asMap(body);
    if (root == null) return null;
    final data = asMap(root['data']) ?? root;
    final raw = data['token'] ?? data['access_token'];
    final value = raw?.toString().trim() ?? '';
    return value.isEmpty ? null : value;
  }

  String _successMessage(HttpResponse response, String fallback) {
    final root = asMap(response.data);
    final message = root?['message']?.toString().trim() ?? '';
    return message.isEmpty ? fallback : message;
  }

  String _message(HttpResponse response, {bool loginContext = false}) {
    final detailed = _firstValidationError(response.data);
    if (detailed != null && detailed.isNotEmpty) return detailed;
    return ApiErrorMessages.fromResponse(
      response,
      loginContext: loginContext,
    );
  }

  String? _firstValidationError(dynamic body) {
    final root = asMap(body);
    final errors = root?['errors'];
    if (errors is! Map || errors.isEmpty) return null;
    final first = errors.values.first;
    if (first is List && first.isNotEmpty) return first.first.toString();
    final text = first?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
