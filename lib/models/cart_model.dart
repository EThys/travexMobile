import 'package:travex/models/cart_item_model.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/json_helpers.dart';

/// Résumé calculé par l'API.
class CartSummary {
  final int itemsCount;
  final int totalQuantity;
  final num total;

  const CartSummary({
    this.itemsCount = 0,
    this.totalQuantity = 0,
    this.total = 0,
  });

  factory CartSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CartSummary();
    return CartSummary(
      itemsCount: asInt(json['items_count']) ?? 0,
      totalQuantity: asInt(json['total_quantity']) ?? 0,
      total: asNum(json['total']) ?? 0,
    );
  }
}

/// Panier de l'utilisateur connecté.
class CartModel {
  final int id;
  final CurrencyModel? currency;
  final List<CartItemModel> items;
  final CartSummary summary;

  const CartModel({
    required this.id,
    this.currency,
    this.items = const [],
    this.summary = const CartSummary(),
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['cart_items'];
    final items = asList(
      rawItems is Map ? rawItems['data'] : rawItems,
      CartItemModel.fromJson,
    );
    final summary = CartSummary.fromJson(asMap(json['summary']));
    return CartModel(
      id: asInt(json['id']) ?? 0,
      currency: asMap(json['currency']) != null
          ? CurrencyModel.fromJson(asMap(json['currency'])!)
          : null,
      items: items,
      summary: json['summary'] == null
          ? CartSummary(
              itemsCount: items.length,
              totalQuantity: items.fold(0, (sum, item) => sum + item.quantity),
              total: items.fold<num>(0, (sum, item) => sum + item.subtotal),
            )
          : summary,
    );
  }

  int get totalQuantity => summary.totalQuantity;
  num get total => summary.total;
  String get currencyLabel => currency?.symbol ?? currency?.name ?? '';

  static const empty = CartModel(id: 0);
}
