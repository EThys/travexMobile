import 'package:get_storage/get_storage.dart';
import 'package:travex/data/product_store.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/product_media_model.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/product_variant_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/requetes.dart';

class ProductCall<T> {
  final bool success;
  final String message;
  final T? data;

  const ProductCall({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Produits, images et variantes du vendeur connecté.
///
/// La liste locale est lue d'abord. L'API est appelée au rafraîchissement
/// et après chaque modification.
class ProductCtrl {
  ProductCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  Future<ProductCall<List<ProductModel>>> list({bool refresh = false}) async {
    final cached = await ProductStore.instance.all();
    if (!refresh && cached.isNotEmpty) {
      return ProductCall(
        success: true,
        message: 'Produits enregistrés sur cet appareil.',
        data: cached,
      );
    }
    final token = _token;
    if (token == null) {
      if (cached.isNotEmpty) {
        return ProductCall(
          success: true,
          message: 'Produits enregistrés sur cet appareil.',
          data: cached,
        );
      }
      return _guest();
    }

    final items = <ProductModel>[];
    var page = 1;
    var lastPage = 1;
    String? message;
    while (page <= lastPage) {
      final body = await getDataAllowErrorJson(
        '${Routes.apiProducts}?page=$page',
        token: token,
      );
      final root = asMap(body);
      if (root == null) {
        if (cached.isNotEmpty) {
          return ProductCall(
            success: true,
            message: 'Produits enregistrés sur cet appareil.',
            data: cached,
          );
        }
        return const ProductCall(
          success: false,
          message: 'Impossible de joindre le serveur.',
        );
      }
      if (root['success'] == false) {
        if (cached.isNotEmpty && page == 1) {
          return ProductCall(
            success: true,
            message: _messageOf(root),
            data: cached,
          );
        }
        return ProductCall(success: false, message: _messageOf(root));
      }
      message = root['message']?.toString();
      final chunk = _listOf(root['data'], ProductModel.fromJson);
      items.addAll(chunk);
      lastPage = _lastPage(root['data']) ?? 1;
      page++;
    }

    final previous = {for (final item in cached) item.id: item};
    final merged = [
      for (final item in items) _keepLocalDetails(item, previous[item.id]),
    ];
    await ProductStore.instance.replaceAll(merged);
    return ProductCall(
      success: true,
      message: (message ?? '').trim().isEmpty
          ? 'Liste des produits récupérée.'
          : message!.trim(),
      data: merged,
    );
  }

  Future<ProductCall<ProductModel>> show(int id, {bool refresh = false}) async {
    final cached = await ProductStore.instance.byId(id);
    if (!refresh && cached != null && cached.media.isNotEmpty) {
      return ProductCall(success: true, message: 'Produit enregistré.', data: cached);
    }
    final token = _token;
    if (token == null) {
      if (cached != null) {
        return ProductCall(success: true, message: 'Produit enregistré.', data: cached);
      }
      return _guest();
    }
    final body = await getDataAllowErrorJson(Routes.apiProduct(id), token: token);
    final parsed = _productOf(body);
    if (parsed.success && parsed.data != null) {
      await ProductStore.instance.upsert(parsed.data!);
      return parsed;
    }
    if (cached != null) {
      return ProductCall(success: true, message: parsed.message, data: cached);
    }
    return parsed;
  }

  Future<ProductCall<ProductModel>> create(Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postData(Routes.apiProducts, payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<ProductCall<ProductModel>> update(int id, Map<String, dynamic> payload) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await putData(Routes.apiProduct(id), payload, token: token);
    return _keep(await _fromHttp(response));
  }

  Future<ProductCall<ProductModel>> publish(int id) async {
    return _status(Routes.apiProductPublish(id), 'Produit publié avec succès.');
  }

  Future<ProductCall<ProductModel>> unpublish(int id) async {
    return _status(Routes.apiProductUnpublish(id), 'Produit dépublié avec succès.');
  }

  Future<ProductCall<ProductModel>> _status(String path, String fallback) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await patchData(path, const {}, token: token);
    final call = await _fromHttp(response);
    if (!call.success) {
      return ProductCall(success: false, message: call.message.isEmpty ? fallback : call.message);
    }
    return _keep(call);
  }

  Future<ProductCall<void>> remove(int id) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiProduct(id), token: token);
    if (!response.status) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    await ProductStore.instance.remove(id);
    return ProductCall(
      success: true,
      message: _httpMessage(response, fallback: 'Produit supprimé avec succès.'),
    );
  }

  Future<ProductCall<List<ProductMediaModel>>> media(int productId) async {
    final token = _token;
    if (token == null) return _guest();
    final body = await getDataAllowErrorJson(Routes.apiProductMedia(productId), token: token);
    final root = asMap(body);
    if (root == null) {
      return const ProductCall(success: false, message: 'Impossible de joindre le serveur.');
    }
    if (root['success'] == false) {
      return ProductCall(success: false, message: _messageOf(root));
    }
    return ProductCall(
      success: true,
      message: root['message']?.toString() ?? 'Images récupérées.',
      data: _listOf(root['data'], ProductMediaModel.fromJson),
    );
  }

  Future<ProductCall<ProductMediaModel>> addMedia(
    int productId,
    String filePath, {
    bool refresh = true,
  }) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postMultipart(
      Routes.apiProductMedia(productId),
      fileField: 'file',
      filePath: filePath,
      token: token,
    );
    final root = asMap(response.data);
    if (!response.status || root == null || root['success'] == false) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    final map = asMap(root['data']);
    if (map == null) {
      return const ProductCall(success: false, message: 'Image envoyée, réponse incomplète.');
    }
    if (refresh) await show(productId, refresh: true);
    return ProductCall(
      success: true,
      message: root['message']?.toString() ?? 'Image ajoutée avec succès.',
      data: ProductMediaModel.fromJson(map),
    );
  }

  Future<ProductCall<void>> setPrimaryMedia(int productId, int mediaId) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await patchData(
      Routes.apiProductMediaPrimary(productId, mediaId),
      const {},
      token: token,
    );
    if (!response.status) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    await show(productId, refresh: true);
    return ProductCall(
      success: true,
      message: _httpMessage(response, fallback: 'Image principale définie.'),
    );
  }

  Future<ProductCall<void>> removeMedia(int productId, int mediaId) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(
      Routes.apiProductMediaItem(productId, mediaId),
      token: token,
    );
    if (!response.status) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    await show(productId, refresh: true);
    return ProductCall(
      success: true,
      message: _httpMessage(response, fallback: 'Image supprimée.'),
    );
  }

  Future<ProductCall<ProductVariantModel>> saveVariant(
    int productId,
    Map<String, dynamic> payload, {
    int? variantId,
  }) async {
    final token = _token;
    if (token == null) return _guest();
    final response = variantId == null
        ? await postData(Routes.apiProductVariants(productId), payload, token: token)
        : await putData(
            Routes.apiProductVariant(productId, variantId),
            payload,
            token: token,
          );
    final root = asMap(response.data);
    if (!response.status || root == null || root['success'] == false) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    final map = asMap(root['data']);
    if (map == null) {
      return const ProductCall(success: false, message: 'Variante enregistrée, réponse incomplète.');
    }
    await show(productId, refresh: true);
    return ProductCall(
      success: true,
      message: root['message']?.toString() ?? 'Variante enregistrée.',
      data: ProductVariantModel.fromJson(map),
    );
  }

  Future<ProductCall<void>> removeVariant(int productId, int variantId) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(
      Routes.apiProductVariant(productId, variantId),
      token: token,
    );
    if (!response.status) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    await show(productId, refresh: true);
    return ProductCall(
      success: true,
      message: _httpMessage(response, fallback: 'Variante supprimée.'),
    );
  }

  ProductModel _keepLocalDetails(ProductModel incoming, ProductModel? cached) {
    if (cached == null) return incoming;
    final media = incoming.media.isEmpty ? cached.media : incoming.media;
    final variants = incoming.variants.isEmpty ? cached.variants : incoming.variants;
    if (identical(media, incoming.media) && identical(variants, incoming.variants)) {
      return incoming;
    }
    return incoming.copyWith(
      media: media,
      variants: variants,
      mediaCount: incoming.mediaCount == 0 ? media.length : incoming.mediaCount,
      variantsCount:
          incoming.variantsCount == 0 ? variants.length : incoming.variantsCount,
    );
  }

  Future<ProductCall<ProductModel>> _keep(ProductCall<ProductModel> call) async {
    if (call.success && call.data != null) {
      await ProductStore.instance.upsert(call.data!);
    }
    return call;
  }

  Future<ProductCall<ProductModel>> _fromHttp(HttpResponse response) async {
    if (!response.status) {
      return ProductCall(success: false, message: _httpMessage(response));
    }
    return _productOf(response.data);
  }

  ProductCall<ProductModel> _productOf(dynamic body) {
    final root = asMap(body);
    if (root == null) {
      return const ProductCall(success: false, message: 'Impossible de joindre le serveur.');
    }
    if (root['success'] == false) {
      return ProductCall(success: false, message: _messageOf(root));
    }
    final map = asMap(root['data']);
    if (map == null) {
      return const ProductCall(success: false, message: 'Produit introuvable.');
    }
    return ProductCall(
      success: true,
      message: root['message']?.toString() ?? 'Produit récupéré.',
      data: ProductModel.fromJson(map),
    );
  }

  List<T> _listOf<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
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

  int? _lastPage(dynamic data) {
    final map = asMap(data);
    final meta = asMap(map?['meta']);
    return asInt(meta?['last_page']);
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

  String _httpMessage(HttpResponse response, {String fallback = 'Action impossible pour le moment.'}) {
    final root = asMap(response.data);
    if (root != null) {
      final detailed = _messageOf(root);
      if (detailed != 'Action impossible pour le moment.') return detailed;
    }
    final text = response.errorMsg?.trim();
    if (text != null && text.isNotEmpty) return text;
    return fallback;
  }

  ProductCall<T> _guest<T>() {
    return const ProductCall(
      success: false,
      message: 'Connectez-vous pour gérer vos produits.',
    );
  }
}
