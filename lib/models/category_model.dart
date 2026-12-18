import 'package:travex/models/json_helpers.dart';

/// `categories`
class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final String? image;
  final bool isActive;
  final int? parentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final List<CategoryModel> children;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.isActive = true,
    this.parentId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.children = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        description: asString(json['description']),
        image: asString(json['image_url'] ?? json['image']),
        isActive: asBool(json['is_active'], fallback: true),
        parentId: asInt(json['parent_id']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
        children: asList(json['children'], CategoryModel.fromJson),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'image': image,
        'is_active': isActive,
        'parent_id': parentId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
