import 'package:get_storage/get_storage.dart';
import 'package:travex/data/address_store.dart';
import 'package:travex/data/country_store.dart';
import 'package:travex/models/country_model.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/user_address_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/api_error_message.dart';
import 'package:travex/utils/requetes.dart';

class AddressCall<T> {
  final bool success;
  final String message;
  final T? data;

  const AddressCall({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Adresses de livraison de l’utilisateur connecté.
/// Les appels HTTP passent par `utils/requetes.dart`.
class AddressCtrl {
  AddressCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  Future<List<CountryModel>> cachedCountries() async {
    final stored = await CountryStore.instance.all();
    if (stored.isNotEmpty) return stored;
    final legacy = _readModels(StockageKeys.countriesKey, CountryModel.fromJson);
    if (legacy.isNotEmpty) {
      await CountryStore.instance.replaceAll(legacy);
    }
    return legacy;
  }

  Future<List<UserAddressModel>> cachedAddresses() async {
    final stored = await AddressStore.instance.all();
    if (stored.isNotEmpty) return stored;
    final legacy = _readModels(StockageKeys.addressesKey, UserAddressModel.fromJson);
    if (legacy.isNotEmpty) await AddressStore.instance.replaceAll(legacy);
    return legacy;
  }

  /// [refresh] interroge l'API. Sinon les adresses locales sont renvoyées.
  Future<AddressCall<List<UserAddressModel>>> list({bool refresh = false}) async {
    final cached = await cachedAddresses();
    if (!refresh && cached.isNotEmpty) {
      return AddressCall(
        success: true,
        message: 'Adresses enregistrées sur cet appareil.',
        data: cached,
      );
    }
    final token = _token;
    if (token == null) return _offlineList(cached);
    final body = await getDataAllowErrorJson(Routes.apiAddresses, token: token);
    if (asMap(body) == null) return _offlineList(cached);
    final parsed = _parseList(body, UserAddressModel.fromJson);
    if (parsed.success && parsed.data != null) {
      await AddressStore.instance.replaceAll(parsed.data!);
    }
    return parsed;
  }

  Future<AddressCall<List<CountryModel>>> countries({bool refresh = false}) async {
    final cached = await cachedCountries();
    if (!refresh && cached.isNotEmpty) {
      return AddressCall(
        success: true,
        message: 'Données enregistrées sur cet appareil.',
        data: cached,
      );
    }
    final body = await getDataAllowErrorJson(Routes.apiCountries, token: _token);
    if (asMap(body) == null) return _offlineList(cached);
    final parsed = _parseList(body, CountryModel.fromJson);
    if (parsed.success && parsed.data != null) {
      await CountryStore.instance.replaceAll(parsed.data!);
    }
    return parsed;
  }

  Future<AddressCall<UserAddressModel>> create(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postData(
      Routes.apiAddresses,
      payload,
      token: token,
      allowDefaultToken: false,
    );
    final parsed = _parseOne(response);
    if (parsed.success && parsed.data != null) await _upsertAddress(parsed.data!);
    return parsed;
  }

  Future<AddressCall<UserAddressModel>> update(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await putData(Routes.apiAddress(id), payload, token: token);
    final parsed = _parseOne(response);
    if (parsed.success && parsed.data != null) await _upsertAddress(parsed.data!);
    return parsed;
  }

  Future<AddressCall<UserAddressModel>> setDefault(int id) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await patchData(
      Routes.apiAddressDefault(id),
      const {},
      token: token,
    );
    final parsed = _parseOne(response);
    if (parsed.success && parsed.data != null) await _upsertAddress(parsed.data!);
    return parsed;
  }

  Future<AddressCall<void>> remove(int id) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiAddress(id), token: token);
    if (!response.status) {
      return AddressCall(success: false, message: _httpMessage(response));
    }
    final remaining = (await cachedAddresses()).where((a) => a.id != id).toList();
    await AddressStore.instance.replaceAll(remaining);
    return const AddressCall(
      success: true,
      message: 'Adresse retirée.',
    );
  }

  AddressCall<List<T>> _offlineList<T>(
    List<T> cached, {
    AddressCall<List<T>>? fallback,
  }) {
    if (cached.isNotEmpty) {
      return AddressCall(
        success: true,
        message: 'Données enregistrées sur cet appareil.',
        data: cached,
      );
    }
    return fallback ?? _guest();
  }

  List<T> _readModels<T>(
    String key,
    T Function(Map<String, dynamic>) mapItem,
  ) {
    final raw = _storage.read(key);
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => mapItem(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> _upsertAddress(UserAddressModel address) async {
    final next = <UserAddressModel>[];
    var found = false;
    for (final item in await cachedAddresses()) {
      if (item.id == address.id) {
        next.add(address);
        found = true;
      } else if (address.isDefault && item.isDefault) {
        next.add(
          UserAddressModel.fromJson({
            ...item.toJson(),
            'is_default': false,
          }),
        );
      } else {
        next.add(item);
      }
    }
    if (!found) next.insert(0, address);
    await AddressStore.instance.replaceAll(next);
  }

  AddressCall<T> _guest<T>() {
    return const AddressCall(
      success: false,
      message: 'Connectez-vous pour gérer vos adresses de livraison.',
    );
  }

  AddressCall<List<T>> _parseList<T>(
    dynamic body,
    T Function(Map<String, dynamic>) mapItem,
  ) {
    final root = asMap(body);
    if (root == null) {
      return const AddressCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return AddressCall(success: false, message: _bodyMessage(root));
    }
    final items = _itemMaps(root['data']).map(mapItem).toList();
    final message = root['message']?.toString().trim();
    return AddressCall(
      success: true,
      message: message == null || message.isEmpty ? 'OK' : message,
      data: items,
    );
  }

  AddressCall<UserAddressModel> _parseOne(HttpResponse response) {
    if (!response.status) {
      return AddressCall(success: false, message: _httpMessage(response));
    }
    final root = asMap(response.data);
    final data = asMap(root?['data']);
    if (data == null || data['id'] == null) {
      return const AddressCall(
        success: false,
        message: 'Réponse d’adresse incomplète.',
      );
    }
    final message = root?['message']?.toString().trim();
    return AddressCall(
      success: true,
      message: message == null || message.isEmpty ? 'Adresse enregistrée.' : message,
      data: UserAddressModel.fromJson(data),
    );
  }

  List<Map<String, dynamic>> _itemMaps(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    final nested = asMap(data)?['data'];
    if (nested is List) {
      return nested
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  String _bodyMessage(Map<String, dynamic> body) {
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

  String _httpMessage(HttpResponse response) {
    final detailed = _bodyMessage(asMap(response.data) ?? const {});
    if (detailed != 'Action impossible pour le moment.') return detailed;
    return ApiErrorMessages.fromResponse(response);
  }
}
