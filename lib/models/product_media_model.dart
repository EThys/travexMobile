import 'package:travex/models/json_helpers.dart';

/// `product_media`
class ProductMediaModel {
  final int id;
  final int productId;
  final String mediaType;
  final String filePath;
  final bool isPrimary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductMediaModel({
    required this.id,
    required this.productId,
    this.mediaType = 'image',
    required this.filePath,
    this.isPrimary = false,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductMediaModel.fromJson(Map<String, dynamic> json) => ProductMediaModel(
        id: asInt(json['id']) ?? 0,
        productId: asInt(json['product_id']) ?? 0,
        mediaType: asString(json['media_type']) ?? 'image',
        filePath: asString(json['file_url'] ?? json['file_path']) ?? '',
        isPrimary: asBool(json['is_primary']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'media_type': mediaType,
        'file_path': filePath,
        'file_url': filePath,
        'is_primary': isPrimary,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
