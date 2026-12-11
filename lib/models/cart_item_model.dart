import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/product_model.dart';

/// `cart_items`
class CartItemModel {
  final int id;
  final int cartId;
  final int productId;
  final int quantity;
  final ProductModel? product;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const CartItemModel({
    required this.id,
    required this.cartId,
    required this.productId,
    this.quantity = 1,
    this.product,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
        id: asInt(json['id']) ?? 0,
        cartId: asInt(json['cart_id']) ?? 0,
        productId: asInt(json['product_id']) ?? 0,
        quantity: asInt(json['quantity']) ?? 1,
        product: asMap(json['product']) != null
            ? ProductModel.fromJson(asMap(json['product'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'cart_id': cartId,
        'product_id': productId,
        'quantity': quantity,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
