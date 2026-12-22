import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/models/cart_model.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';
import 'package:travex/utils/requetes.dart';

class CartCall {
  final bool success;
  final String message;
  final CartModel? cart;

  const CartCall({
    required this.success,
    required this.message,
    this.cart,
  });
}

/// Panier de l'utilisateur connecté.
class CartCtrl {
  CartCtrl({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  /// Nombre d'articles, partagé par l'accueil et le fil.
  static final count = ValueNotifier<int>(0);
  static CartModel? current;

  String? get _token {
    final raw = _storage.read(StockageKeys.tokenKey)?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  bool get isLoggedIn => _token != null;

  Future<CartCall> show() async {
    final token = _token;
    if (token == null) return _guest();
    final body = await getDataAllowErrorJson(Routes.apiCart, token: token);
    return _fromBody(body, emptyMessage: 'Panier vide.');
  }

  Future<CartCall> add({
    required int productId,
    int quantity = 1,
    int? variantId,
  }) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await postData(
      Routes.apiCartItems,
      {
        'product_id': productId,
        'quantity': quantity,
        if (variantId != null) 'variant_id': variantId,
      },
      token: token,
    );
    return _fromHttp(response);
  }

  /// Ajoute plusieurs lignes, par exemple deux variantes du même article.
  Future<CartCall> addLines(
    List<({int productId, int quantity, int? variantId})> lines,
  ) async {
    if (lines.isEmpty) {
      return const CartCall(
        success: false,
        message: 'Choisissez au moins une variante.',
      );
    }
    CartCall? last;
    for (final line in lines) {
      last = await add(
        productId: line.productId,
        quantity: line.quantity,
        variantId: line.variantId,
      );
      if (!last.success) return last;
    }
    return last!;
  }

  Future<CartCall> updateQuantity({
    required int itemId,
    required int quantity,
  }) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await patchData(
      Routes.apiCartItem(itemId),
      {'quantity': quantity},
      token: token,
    );
    return _fromHttp(response);
  }

  Future<CartCall> remove(int itemId) async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiCartItem(itemId), token: token);
    return _fromHttp(response);
  }

  Future<CartCall> clear() async {
    final token = _token;
    if (token == null) return _guest();
    final response = await deleteData(Routes.apiCart, token: token);
    return _fromHttp(response);
  }

  CartCall _guest() {
    count.value = 0;
    current = null;
    return const CartCall(
      success: false,
      message: 'Connectez-vous pour utiliser le panier.',
    );
  }

  CartCall _fromHttp(HttpResponse response) {
    if (!response.status) {
      final root = asMap(response.data);
      return CartCall(
        success: false,
        message: root == null ? 'Action impossible pour le moment.' : _messageOf(root),
      );
    }
    return _fromBody(response.data, emptyMessage: 'Panier mis à jour.');
  }

  CartCall _fromBody(dynamic body, {required String emptyMessage}) {
    final root = asMap(body);
    if (root == null) {
      return const CartCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return CartCall(success: false, message: _messageOf(root));
    }
    final data = asMap(root['data']);
    final cart = data == null ? CartModel.empty : CartModel.fromJson(data);
    current = cart;
    count.value = cart.totalQuantity;
    final message = root['message']?.toString().trim();
    return CartCall(
      success: true,
      message: message == null || message.isEmpty ? emptyMessage : message,
      cart: cart,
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
    if (message.isNotEmpty) return message;
    return 'Action impossible pour le moment.';
  }
}
