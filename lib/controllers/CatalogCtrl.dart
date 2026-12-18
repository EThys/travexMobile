import 'package:get_storage/get_storage.dart';
import 'package:travex/data/catalog_store.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/requetes.dart';

class CatalogCall<T> {
  final bool success;
  final String message;
  final T? data;

  const CatalogCall({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Catégories et devises : cache local, puis API.
class CatalogCtrl {
  CatalogCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  Future<CatalogCall<List<CategoryModel>>> categories({bool refresh = false}) async {
    final cached = await CatalogStore.instance.categories();
    if (!refresh && cached.isNotEmpty) {
      return CatalogCall(success: true, message: 'Catégories enregistrées.', data: cached);
    }
    final token = _token;
    if (token == null) {
      return CatalogCall(
        success: cached.isNotEmpty,
        message: cached.isNotEmpty ? 'Catégories enregistrées.' : 'Connectez-vous.',
        data: cached,
      );
    }
    final items = <CategoryModel>[];
    var page = 1;
    var lastPage = 1;
    while (page <= lastPage) {
      final body = await getDataAllowErrorJson(
        '${Routes.apiCategories}?per_page=100&page=$page',
        token: token,
      );
      final root = asMap(body);
      if (root == null || root['success'] == false) {
        if (cached.isNotEmpty) {
          return CatalogCall(success: true, message: 'Catégories enregistrées.', data: cached);
        }
        return CatalogCall(
          success: false,
          message: root == null
              ? 'Impossible de joindre le serveur.'
              : (root['message']?.toString() ?? 'Catégories indisponibles.'),
        );
      }
      items.addAll(_list(root['data'], CategoryModel.fromJson));
      lastPage = asInt(asMap(asMap(root['data'])?['meta'])?['last_page']) ?? 1;
      page++;
    }
    await CatalogStore.instance.saveCategories(items);
    return CatalogCall(success: true, message: 'Catégories récupérées.', data: items);
  }

  Future<CatalogCall<List<CurrencyModel>>> currencies({bool refresh = false}) async {
    final cached = await CatalogStore.instance.currencies();
    if (!refresh && cached.isNotEmpty) {
      return CatalogCall(success: true, message: 'Devises enregistrées.', data: cached);
    }
    final body = await getDataAllowErrorJson(Routes.apiCurrencies);
    final root = asMap(body);
    if (root == null || root['success'] == false) {
      if (cached.isNotEmpty) {
        return CatalogCall(success: true, message: 'Devises enregistrées.', data: cached);
      }
      return CatalogCall(
        success: false,
        message: root == null
            ? 'Impossible de joindre le serveur.'
            : (root['message']?.toString() ?? 'Devises indisponibles.'),
      );
    }
    final items = _list(root['data'], CurrencyModel.fromJson);
    await CatalogStore.instance.saveCurrencies(items);
    return CatalogCall(success: true, message: 'Devises récupérées.', data: items);
  }

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    final raw = data is List
        ? data
        : data is Map
            ? data['data']
            : null;
    if (raw is! List) return const [];
    return raw
        .map((item) => asMap(item))
        .whereType<Map<String, dynamic>>()
        .map(parse)
        .toList();
  }
}
