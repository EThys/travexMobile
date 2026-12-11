import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/cart_item_model.dart';
import 'package:travex/models/currency_model.dart';

/// `carts`
class CartModel {
  final int id;
  final int userId;
  final int currencyId;
  final CurrencyModel? currency;
  final List<CartItemModel> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CartModel({
    required this.id,
    required this.userId,
    required this.currencyId,
    this.currency,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        items: asList(json['items'] ?? json['cart_items'], CartItemModel.fromJson),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'currency_id': currencyId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
}
