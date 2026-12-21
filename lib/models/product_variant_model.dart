import 'package:travex/models/json_helpers.dart';

/// `product_variants`
class ProductVariantModel {
  final int id;
  final int productId;
  final String name;
  final num? price;
  final num? effectivePrice;
  final Map<String, dynamic>? attributes;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.name,
    this.price,
    this.effectivePrice,
    this.attributes,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) => ProductVariantModel(
        id: asInt(json['id']) ?? 0,
        productId: asInt(json['product_id']) ?? 0,
        name: asString(json['name']) ?? '',
        price: asNum(json['price']),
        effectivePrice: asNum(json['effective_price'] ?? json['price']),
        attributes: asMap(json['attributes']),
        status: asString(json['status']) ?? 'active',
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'name': name,
        'price': price,
        'effective_price': effectivePrice,
        'attributes': attributes,
        'status': status,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  bool get isActive => status == 'active';

  /// Prix facturé : celui de la variante, sinon celui du produit.
  num chargedPrice(num productPrice) => effectivePrice ?? price ?? productPrice;

  /// La variante n'a pas de prix propre : le prix de l'article s'applique.
  bool get usesProductPrice => price == null;
}
