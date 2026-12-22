import 'package:travex/models/json_helpers.dart';

/// Article renvoyé par `CartItemResource`.
class CartItemModel {
  final int id;
  final int quantity;
  final int productId;
  final String title;
  final String? imageUrl;
  final num productPrice;
  final int? variantId;
  final String? variantName;
  final num? variantPrice;
  final num? variantEffectivePrice;
  final num unitPrice;
  final num subtotal;
  final int? shopId;
  final String? shopName;

  const CartItemModel({
    required this.id,
    required this.quantity,
    required this.productId,
    required this.title,
    this.imageUrl,
    this.productPrice = 0,
    this.variantId,
    this.variantName,
    this.variantPrice,
    this.variantEffectivePrice,
    required this.unitPrice,
    required this.subtotal,
    this.shopId,
    this.shopName,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final product = asMap(json['product']);
    final variant = asMap(json['variant']);
    final shop = asMap(json['shop']);
    final productId = asInt(product?['id'] ?? json['product_id']) ?? 0;
    final productPrice = asNum(product?['price'] ?? json['price']) ?? 0;
    final variantPrice = asNum(variant?['price']);
    final variantEffectivePrice = asNum(variant?['effective_price']);
    final quantity = asInt(json['quantity']) ?? 1;
    final unit = asNum(json['unit_price']) ??
        variantEffectivePrice ??
        variantPrice ??
        productPrice;
    final subtotal = asNum(json['subtotal']) ?? unit * quantity;
    return CartItemModel(
      id: asInt(json['id']) ?? 0,
      quantity: quantity,
      productId: productId,
      title: asString(product?['title'] ?? json['title']) ?? 'Produit',
      imageUrl: asString(product?['primary_image'] ?? json['primary_image']),
      productPrice: productPrice,
      variantId: asInt(variant?['id'] ?? json['product_variant_id']),
      variantName: asString(variant?['name']),
      variantPrice: variantPrice,
      variantEffectivePrice: variantEffectivePrice,
      unitPrice: unit,
      subtotal: subtotal,
      shopId: asInt(shop?['id']),
      shopName: asString(shop?['name']),
    );
  }

  /// Le prix facturé vient de l'article, pas d'un prix propre à la variante.
  bool get usesProductPrice => variantId == null || variantPrice == null;

  String get priceHint =>
      usesProductPrice ? 'Prix de l’article' : 'Prix de la variante';
}
