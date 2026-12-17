import 'package:get_storage/get_storage.dart';
import 'package:travex/data/shop_store.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/api_error_message.dart';
import 'package:travex/utils/requetes.dart';

class ShopCall<T> {
  final bool success;
  final String message;
  final T? data;

  const ShopCall({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Boutiques du vendeur connecté : liste, fiche, création, modification, suppression.
///
/// L’API ne renvoie que les boutiques de son profil vendeur.
/// La création exige un profil `approved` et `active`.
class ShopCtrl {
  ShopCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  /// [refresh] interroge l'API. Sinon les boutiques locales sont renvoyées.
  Future<ShopCall<List<ShopModel>>> list({bool refresh = false}) async {
    final cached = await ShopStore.instance.all();
    if (!refresh && cached.isNotEmpty) {
      return ShopCall(
        success: true,
        message: 'Boutiques enregistrées sur cet appareil.',
        data: cached,
      );
    }
    final token = _token;
    if (token == null) {
      if (cached.isNotEmpty) {
        return ShopCall(
          success: true,
          message: 'Boutiques enregistrées sur cet appareil.',
          data: cached,
        );
      }
      return _guest();
    }
    final body = await getDataAllowErrorJson(Routes.apiShops, token: token);
    final root = asMap(body);
    if (root == null) {
      if (cached.isNotEmpty) {
        return ShopCall(
          success: true,
          message: 'Boutiques enregistrées sur cet appareil.',
          data: cached,
        );
      }
      return const ShopCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return ShopCall(success: false, message: _messageOf(root));
    }
    final items = _shopsOf(root['data']);
    await ShopStore.instance.replaceAll(items);
    final message = root['message']?.toString().trim();
    return ShopCall(
      success: true,
      message: message == null || message.isEmpty
          ? 'Liste des boutiques récupérée.'
          : message,
      data: items,
    );
  }

  Future<ShopCall<ShopModel>> show(int id) async {
    final token = _token;
    if (token == null) return _guest();
    final body = await getDataAllowErrorJson(Routes.apiShop(id), token: token);
    return _one(body);
  }

  Future<ShopCall<ShopModel>> create(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postData(Routes.apiShops, payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<ShopCall<ShopModel>> update(int id, Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await putData(Routes.apiShop(id), payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<ShopCall<void>> remove(int id) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiShop(id), token: token);
    if (!response.status) {
      return ShopCall(success: false, message: _httpMessage(response));
    }
    final root = asMap(response.data);
    if (root != null && root['success'] == false) {
      return ShopCall(success: false, message: _messageOf(root));
    }
    await ShopStore.instance.remove(id);
    final message = root?['message']?.toString().trim();
    return ShopCall(
      success: true,
      message: message == null || message.isEmpty
          ? 'Boutique supprimée avec succès.'
          : message,
    );
  }

  Future<ShopCall<ShopModel>> _keep(ShopCall<ShopModel> call) async {
    final shop = call.data;
    if (call.success && shop != null) await ShopStore.instance.upsert(shop);
    return call;
  }

  ShopCall<T> _guest<T>() {
    return const ShopCall(
      success: false,
      message: 'Connectez-vous pour gérer vos boutiques.',
    );
  }

  Future<ShopCall<ShopModel>> _fromHttp(HttpResponse response) async {
    if (!response.status) {
      return ShopCall(success: false, message: _httpMessage(response));
    }
    return _one(response.data);
  }

  ShopCall<ShopModel> _one(dynamic body) {
    final root = asMap(body);
    if (root == null) {
      return const ShopCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return ShopCall(success: false, message: _messageOf(root));
    }
    final data = asMap(root['data']);
    if (data == null || asInt(data['id']) == null) {
      return const ShopCall(
        success: false,
        message: 'Réponse de boutique incomplète.',
      );
    }
    final message = root['message']?.toString().trim();
    return ShopCall(
      success: true,
      message: message == null || message.isEmpty ? 'Boutique enregistrée.' : message,
      data: ShopModel.fromJson(data),
    );
  }

  List<ShopModel> _shopsOf(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ShopModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    final map = asMap(data);
    if (map == null) return const [];
    final nested = map['data'];
    if (nested is List) return _shopsOf(nested);
    if (asInt(map['id']) != null) return [ShopModel.fromJson(map)];
    return const [];
  }

  String _httpMessage(HttpResponse response) {
    final detailed = _messageOf(asMap(response.data) ?? const {});
    if (detailed != 'Action impossible pour le moment.') return detailed;
    return ApiErrorMessages.fromResponse(response);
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
    if (message.isNotEmpty) return message;
    return 'Action impossible pour le moment.';
  }
}
