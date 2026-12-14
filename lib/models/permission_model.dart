/// Spatie `permissions` — migration `create_permission_tables`.
class PermissionModel {
  final int id;
  final String name;
  final String guardName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PermissionModel({
    required this.id,
    required this.name,
    this.guardName = 'web',
    this.createdAt,
    this.updatedAt,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      guardName: (json['guard_name'] ?? 'web').toString(),
      createdAt: _asDate(json['created_at']),
      updatedAt: _asDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'guard_name': guardName,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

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
