import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/permission_model.dart';
import 'package:travex/models/role_model.dart';
import 'package:travex/models/user_address_model.dart';
import 'package:travex/models/user_profile_model.dart';

/// Table `users` — migration `create_users_table` + Spatie roles.
class UserModel {
  final int id;
  final String name;
  final String? lastName;
  final String? status;
  final String email;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<RoleModel> roles;
  final List<PermissionModel> permissions;
  final UserProfileModel? profile;
  final List<UserAddressModel> addresses;

  /// Champs optionnels exposés par l’API.
  final String? phone;
  final String? avatarUrl;
  final String? countryCode;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.lastName,
    this.status,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.roles = const [],
    this.permissions = const [],
    this.profile,
    this.addresses = const [],
    this.phone,
    this.avatarUrl,
    this.countryCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: asInt(json['id']) ?? 0,
      name: asString(json['name']) ?? '',
      lastName: asString(json['last_name']),
      status: asString(json['status']),
      email: asString(json['email']) ?? '',
      emailVerifiedAt: asDate(json['email_verified_at']),
      createdAt: asDate(json['created_at']),
      updatedAt: asDate(json['updated_at']),
      roles: _parseRoles(json['roles']),
      permissions: _parsePermissions(json['permissions']),
      profile: asMap(json['profile'] ?? json['user_profile']) != null
          ? UserProfileModel.fromJson(
              asMap(json['profile'] ?? json['user_profile'])!,
            )
          : null,
      addresses: asList(
        json['addresses'] ?? json['user_addresses'],
        UserAddressModel.fromJson,
      ),
      phone: asString(json['phone']),
      avatarUrl: asString(
        json['avatar_url'] ?? json['avatar'] ?? json['profile_photo_url'],
      ),
      countryCode: asString(json['country_code']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (lastName != null) 'last_name': lastName,
        'full_name': fullName,
        if (status != null) 'status': status,
        'email': email,
        'email_verified_at': emailVerifiedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'roles': roles.map((e) => e.toJson()).toList(),
        'permissions': permissions.map((e) => e.toJson()).toList(),
        if (phone != null) 'phone': phone,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (countryCode != null) 'country_code': countryCode,
        if (profile != null) 'profile': profile!.toJson(),
      };

  bool get isEmailVerified => emailVerifiedAt != null;

  String get fullName {
    final last = (lastName ?? '').trim();
    if (last.isEmpty) return name;
    return '$name $last'.trim();
  }

  bool hasRole(String roleName) =>
      roles.any((r) => r.name.toLowerCase() == roleName.toLowerCase());

  bool hasPermission(String permissionName) {
    if (permissions.any((p) => p.name == permissionName)) return true;
    return roles.any(
      (r) => r.permissions.any((p) => p.name == permissionName),
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final list = parts.toList();
    if (list.isEmpty) return 'T';
    if (list.length == 1) return list.first[0].toUpperCase();
    return (list[0][0] + list[1][0]).toUpperCase();
  }

  UserAddressModel? get defaultAddress =>
      addresses.where((a) => a.isDefault && !a.isRevoked).firstOrNull ??
      addresses.where((a) => !a.isRevoked).firstOrNull;

  UserModel copyWith({
    int? id,
    String? name,
    String? lastName,
    String? status,
    String? email,
    DateTime? emailVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<RoleModel>? roles,
    List<PermissionModel>? permissions,
    UserProfileModel? profile,
    List<UserAddressModel>? addresses,
    String? phone,
    String? avatarUrl,
    String? countryCode,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      status: status ?? this.status,
      email: email ?? this.email,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
      profile: profile ?? this.profile,
      addresses: addresses ?? this.addresses,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  static List<RoleModel> _parseRoles(dynamic raw) {
    if (raw is! List) return const [];
    final out = <RoleModel>[];
    for (final item in raw) {
      if (item is Map) {
        out.add(RoleModel.fromJson(Map<String, dynamic>.from(item)));
      } else if (item is String && item.trim().isNotEmpty) {
        out.add(RoleModel(id: 0, name: item.trim()));
      }
    }
    return out;
  }

  static List<PermissionModel> _parsePermissions(dynamic raw) {
    if (raw is! List) return const [];
    final out = <PermissionModel>[];
    for (final item in raw) {
      if (item is Map) {
        out.add(PermissionModel.fromJson(Map<String, dynamic>.from(item)));
      } else if (item is String) {
        out.add(PermissionModel(id: 0, name: item));
      }
    }
    return out;
  }
}
