import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/seller_profile_model.dart';

/// `shops`
class ShopModel {
  final int id;
  final int sellerProfileId;
  final String name;
  final String? description;
  final String? logoPath;
  /// URL renvoyée par l’API (`logo_url`). `logo_path` reste le chemin stocké.
  final String? logoUrl;
  final String? phone;
  final String? address;
  final String status;
  final int? categoryId;
  final int productsCount;
  final SellerProfileModel? sellerProfile;
  final CategoryModel? category;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ShopModel({
    required this.id,
    required this.sellerProfileId,
    required this.name,
    this.description,
    this.logoPath,
    this.logoUrl,
    this.phone,
    this.address,
    this.status = 'active',
    this.categoryId,
    this.productsCount = 0,
    this.sellerProfile,
    this.category,
    this.createdAt,
    this.updatedAt,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) => ShopModel(
        id: asInt(json['id']) ?? 0,
        sellerProfileId: asInt(json['seller_profile_id']) ?? 0,
        name: asString(json['name']) ?? '',
        description: asString(json['description']),
        logoPath: asString(json['logo_path']),
        logoUrl: asString(json['logo_url'] ?? json['logo_path']),
        phone: asString(json['phone']),
        address: asString(json['address']),
        status: asString(json['status']) ?? 'active',
        categoryId: asInt(json['category_id']),
        productsCount: asInt(json['products_count']) ?? 0,
        sellerProfile: asMap(json['seller_profile']) != null
            ? SellerProfileModel.fromJson(asMap(json['seller_profile'])!)
            : null,
        category: asMap(json['category']) != null
            ? CategoryModel.fromJson(asMap(json['category'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'seller_profile_id': sellerProfileId,
        'name': name,
        'description': description,
        'logo_path': logoPath,
        if (logoUrl != null) 'logo_url': logoUrl,
        'phone': phone,
        'address': address,
        'status': status,
        'category_id': categoryId,
        'products_count': productsCount,
        if (sellerProfile != null)
          'seller_profile': {
            'id': sellerProfile!.id,
            'display_name': sellerProfile!.displayName,
          },
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  String? get logo => logoUrl ?? logoPath;

  /// Champs acceptés par `POST` et `PUT /v1/shops`.
  Map<String, dynamic> toRequest() => {
        'name': name,
        'description': description,
        'logo_path': logoPath,
        'phone': phone,
        'address': address,
        'category_id': categoryId,
      };
}
