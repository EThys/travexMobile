import 'package:travex/models/permission_model.dart';

/// Spatie `roles` — migration `create_permission_tables`.
class RoleModel {
  final int id;
  final String name;
  final String guardName;
  final List<PermissionModel> permissions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RoleModel({
    required this.id,
    required this.name,
    this.guardName = 'web',
    this.permissions = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final perms = <PermissionModel>[];
    final raw = json['permissions'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          perms.add(PermissionModel.fromJson(item));
        } else if (item is String) {
          perms.add(PermissionModel(id: 0, name: item));
        }
      }
    }

    return RoleModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      guardName: (json['guard_name'] ?? 'web').toString(),
      permissions: perms,
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'guard_name': guardName,
        'permissions': permissions.map((e) => e.toJson()).toList(),
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

  bool get isAdmin => name.toLowerCase() == 'admin';
  bool get isSeller => name.toLowerCase() == 'seller' || name.toLowerCase() == 'vendeur';
  bool get isBuyer => name.toLowerCase() == 'buyer' || name.toLowerCase() == 'acheteur';

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  static DateTime? _asDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}
