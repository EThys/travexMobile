import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/product_media_model.dart';
import 'package:travex/models/product_variant_model.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/models/shop_model.dart';

/// `products`
class ProductModel {
  final int id;
  final int shopId;
  final int sellerProfileId;
  final int? categoryId;
  final String title;
  final String? description;
  final String? condition;
  final num price;
  final int currencyId;
  final String? originCountry;
  final String? originCity;
  final num? weight;
  final String status;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ShopModel? shop;
  final SellerProfileModel? sellerProfile;
  final CategoryModel? category;
  final CurrencyModel? currency;
  final List<ProductMediaModel> media;
  final List<ProductVariantModel> variants;
  final int mediaCount;
  final int variantsCount;

  const ProductModel({
    required this.id,
    required this.shopId,
    required this.sellerProfileId,
    this.categoryId,
    required this.title,
    this.description,
    this.condition,
    required this.price,
    required this.currencyId,
    this.originCountry,
    this.originCity,
    this.weight,
    this.status = 'draft',
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.shop,
    this.sellerProfile,
    this.category,
    this.currency,
    this.media = const [],
    this.variants = const [],
    this.mediaCount = 0,
    this.variantsCount = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: asInt(json['id']) ?? 0,
        shopId: asInt(json['shop_id']) ?? asInt(asMap(json['shop'])?['id']) ?? 0,
        sellerProfileId:
            asInt(json['seller_profile_id']) ?? asInt(asMap(json['seller_profile'])?['id']) ?? 0,
        categoryId: asInt(json['category_id']) ?? asInt(asMap(json['category'])?['id']),
        title: asString(json['title']) ?? '',
        description: asString(json['description']),
        condition: asString(json['condition']),
        price: asNum(json['price']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? asInt(asMap(json['currency'])?['id']) ?? 0,
        originCountry: asString(json['origin_country']),
        originCity: asString(json['origin_city']),
        weight: asNum(json['weight']),
        status: asString(json['status']) ?? 'draft',
        publishedAt: asDate(json['published_at']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        shop: asMap(json['shop']) != null ? ShopModel.fromJson(asMap(json['shop'])!) : null,
        sellerProfile: asMap(json['seller_profile']) != null
            ? SellerProfileModel.fromJson(asMap(json['seller_profile'])!)
            : null,
        category: asMap(json['category']) != null
            ? CategoryModel.fromJson(asMap(json['category'])!)
            : null,
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        media: asList(json['media'] ?? json['product_media'], ProductMediaModel.fromJson),
        variants: asList(
          json['variants'] ?? json['product_variants'],
          ProductVariantModel.fromJson,
        ),
        mediaCount: asInt(json['media_count']) ??
            asList(json['media'] ?? json['product_media'], ProductMediaModel.fromJson).length,
        variantsCount: asInt(json['variants_count']) ??
            asList(
              json['variants'] ?? json['product_variants'],
              ProductVariantModel.fromJson,
            ).length,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop_id': shopId,
        'seller_profile_id': sellerProfileId,
        'category_id': categoryId,
        'title': title,
        'description': description,
        'condition': condition,
        'price': price,
        'currency_id': currencyId,
        'origin_country': originCountry,
        'origin_city': originCity,
        'weight': weight,
        'status': status,
        'published_at': publishedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'media_count': mediaCount,
        'variants_count': variantsCount,
        if (shop != null)
          'shop': {
            'id': shop!.id,
            'name': shop!.name,
            'logo_url': shop!.logo,
            'address': shop!.address,
          },
        if (category != null) 'category': category!.toJson(),
        if (currency != null) 'currency': currency!.toJson(),
        'media': media.map((item) => item.toJson()).toList(),
        'variants': variants.map((item) => item.toJson()).toList(),
      };

  String? get primaryImage {
    final primary = media.where((m) => m.isPrimary).firstOrNull;
    return (primary ?? media.firstOrNull)?.filePath;
  }

  List<String> get imageUrls => media
      .where((m) => m.mediaType == 'image')
      .map((m) => m.filePath)
      .toList();

  bool get isPublished => status == 'published';
  bool get hasPhoto =>
      media.any((item) => item.isPrimary) || media.isNotEmpty || mediaCount > 0;
  bool get canPublish => !isPublished && hasPhoto && shopId != 0;

  ProductModel copyWith({
    List<ProductMediaModel>? media,
    List<ProductVariantModel>? variants,
    int? mediaCount,
    int? variantsCount,
    String? status,
    DateTime? publishedAt,
  }) {
    return ProductModel(
      id: id,
      shopId: shopId,
      sellerProfileId: sellerProfileId,
      categoryId: categoryId,
      title: title,
      description: description,
      condition: condition,
      price: price,
      currencyId: currencyId,
      originCountry: originCountry,
      originCity: originCity,
      weight: weight,
      status: status ?? this.status,
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      shop: shop,
      sellerProfile: sellerProfile,
      category: category,
      currency: currency,
      media: media ?? this.media,
      variants: variants ?? this.variants,
      mediaCount: mediaCount ?? this.mediaCount,
      variantsCount: variantsCount ?? this.variantsCount,
    );
  }
}
