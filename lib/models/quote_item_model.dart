import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/product_model.dart';

/// `quote_items`
class QuoteItemModel {
  final int id;
  final int quoteId;
  final int productId;
  final String productName;
  final num unitPrice;
  final int quantity;
  final num subtotal;
  final ProductModel? product;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const QuoteItemModel({
    required this.id,
    required this.quoteId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    this.quantity = 1,
    required this.subtotal,
    this.product,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory QuoteItemModel.fromJson(Map<String, dynamic> json) => QuoteItemModel(
        id: asInt(json['id']) ?? 0,
        quoteId: asInt(json['quote_id']) ?? 0,
        productId: asInt(json['product_id']) ?? 0,
        productName: asString(json['product_name']) ?? '',
        unitPrice: asNum(json['unit_price']) ?? 0,
        quantity: asInt(json['quantity']) ?? 1,
        subtotal: asNum(json['subtotal']) ?? 0,
        product: asMap(json['product']) != null
            ? ProductModel.fromJson(asMap(json['product'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'quote_id': quoteId,
        'product_id': productId,
        'product_name': productName,
        'unit_price': unitPrice,
        'quantity': quantity,
        'subtotal': subtotal,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
