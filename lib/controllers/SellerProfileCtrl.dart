import 'package:get_storage/get_storage.dart';
import 'package:travex/data/seller_profile_store.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/api_error_message.dart';
import 'package:travex/utils/requetes.dart';

class SellerProfileCall {
  final bool success;
  final String message;
  final SellerProfileModel? profile;

  const SellerProfileCall({
    required this.success,
    required this.message,
    this.profile,
  });
}

/// Profil vendeur de l'utilisateur connecté.
///
/// Un compte sans profil vendeur reste un simple utilisateur :
/// `GET v1/seller-profile` répond alors 404.
class SellerProfileCtrl {
  SellerProfileCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  /// `null` si l'utilisateur n'a pas encore créé de profil vendeur.
  Future<SellerProfileModel?> mine({bool refresh = false}) async {
    final call = await show(refresh: refresh);
    return call.profile;
  }

  /// [refresh] interroge l'API. Sinon le profil vendeur local est renvoyé.
  Future<SellerProfileCall> show({bool refresh = false}) async {
    final local = await SellerProfileStore.instance.read();
    if (!refresh && local != null) {
      return SellerProfileCall(
        success: true,
        message: 'Profil vendeur enregistré sur cet appareil.',
        profile: local,
      );
    }

    final token = _token;
    if (token == null) {
      if (local != null) {
        return SellerProfileCall(
          success: true,
          message: 'Profil vendeur enregistré sur cet appareil.',
          profile: local,
        );
      }
      return _guest();
    }

    final body = await getDataAllowErrorJson(Routes.apiSellerProfile, token: token);
    final root = asMap(body);
    if (root == null) {
      if (local != null) {
        return SellerProfileCall(
          success: true,
          message: 'Profil vendeur enregistré sur cet appareil.',
          profile: local,
        );
      }
      return const SellerProfileCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      final message = _messageOf(root);
      if (_absent(message)) await SellerProfileStore.instance.clear();
      return SellerProfileCall(success: false, message: message);
    }
    final parsed = _fromBody(body, missing: 'Vous n’avez pas encore de profil vendeur.');
    return _keep(parsed);
  }

  Future<SellerProfileCall> create(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postData(Routes.apiSellerProfile, payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<SellerProfileCall> update(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await putData(Routes.apiSellerProfile, payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<SellerProfileCall> _keep(SellerProfileCall call) async {
    final profile = call.profile;
    if (call.success && profile != null) {
      await SellerProfileStore.instance.save(profile);
    }
    return call;
  }

  bool _absent(String message) {
    final text = message.toLowerCase();
    return text.contains('introuvable') || text.contains('pas encore');
  }

  SellerProfileCall _guest() {
    return const SellerProfileCall(
      success: false,
      message: 'Connectez-vous pour devenir vendeur.',
    );
  }

  Future<SellerProfileCall> _fromHttp(HttpResponse response) async {
    if (!response.status) {
      final root = asMap(response.data);
      final detailed = root == null ? null : _messageOf(root);
      return SellerProfileCall(
        success: false,
        message: detailed ?? ApiErrorMessages.fromResponse(response),
      );
    }
    return _fromBody(response.data);
  }

  SellerProfileCall _fromBody(dynamic body, {String? missing}) {
    final root = asMap(body);
    if (root == null) {
      return SellerProfileCall(
        success: false,
        message: missing ?? 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return SellerProfileCall(success: false, message: _messageOf(root));
    }
    final data = asMap(root['data']);
    if (data == null || asInt(data['id']) == null) {
      return SellerProfileCall(
        success: false,
        message: missing ?? 'Profil vendeur introuvable.',
      );
    }
    final message = root['message']?.toString().trim();
    return SellerProfileCall(
      success: true,
      message: message == null || message.isEmpty
          ? 'Profil vendeur enregistré.'
          : message,
      profile: SellerProfileModel.fromJson(data),
    );
  }

  String _messageOf(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      final text = first?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    final message = body['message']?.toString().trim() ?? '';
    if (message.isNotEmpty && message != 'Les données fournies sont invalides.') {
      return message;
    }
    if (message.isNotEmpty) return message;
    return 'Action impossible pour le moment.';
  }
}
