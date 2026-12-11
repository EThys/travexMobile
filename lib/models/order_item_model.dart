import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/product_variant_model.dart';

/// `order_items` — note: migration typo `curreny_id`
class OrderItemModel {
  final int id;
  final int productId;
  final int subOrderId;
  final int quantity;
  final num unitPrice;
  final int currencyId;
  final String titleSnapshot;
  final Map<String, dynamic>? attributesSnapshot;
  final int? productVariantId;
  final ProductModel? product;
  final ProductVariantModel? productVariant;
  final CurrencyModel? currency;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.subOrderId,
    this.quantity = 1,
    required this.unitPrice,
    required this.currencyId,
    required this.titleSnapshot,
    this.attributesSnapshot,
    this.productVariantId,
    this.product,
    this.productVariant,
    this.currency,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
        id: asInt(json['id']) ?? 0,
        productId: asInt(json['product_id']) ?? 0,
        subOrderId: asInt(json['sub_order_id']) ?? 0,
        quantity: asInt(json['quantity']) ?? 1,
        unitPrice: asNum(json['unit_price']) ?? 0,
        currencyId:
            asInt(json['currency_id'] ?? json['curreny_id']) ?? 0,
        titleSnapshot: asString(json['title_snapshot']) ?? '',
        attributesSnapshot: asMap(json['attributes_snapshot']),
        productVariantId: asInt(json['product_variant_id']),
        product: asMap(json['product']) != null
            ? ProductModel.fromJson(asMap(json['product'])!)
            : null,
        productVariant: asMap(json['product_variant']) != null
            ? ProductVariantModel.fromJson(asMap(json['product_variant'])!)
            : null,
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'sub_order_id': subOrderId,
        'quantity': quantity,
        'unit_price': unitPrice,
        'curreny_id': currencyId, // aligné migration actuelle
        'title_snapshot': titleSnapshot,
        'attributes_snapshot': attributesSnapshot,
        'product_variant_id': productVariantId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  num get lineTotal => unitPrice * quantity;
}
