import 'package:travex/models/json_helpers.dart';

/// `user_sessions`
class UserSessionModel {
  final int id;
  final int userId;
  final String? deviceId;
  final String? deviceType;
  final String? ipAddress;
  final DateTime? lastActivityAt;
  final DateTime? expiresAt;
  final DateTime? revokedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserSessionModel({
    required this.id,
    required this.userId,
    this.deviceId,
    this.deviceType,
    this.ipAddress,
    this.lastActivityAt,
    this.expiresAt,
    this.revokedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory UserSessionModel.fromJson(Map<String, dynamic> json) => UserSessionModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        deviceId: asString(json['deviceId'] ?? json['device_id']),
        deviceType: asString(json['device_type']),
        ipAddress: asString(json['ip_address']),
        lastActivityAt: asDate(json['last_activity_at']),
        expiresAt: asDate(json['expires_at']),
        revokedAt: asDate(json['revoked_at']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'deviceId': deviceId,
        'device_type': deviceType,
        'ip_address': ipAddress,
        'last_activity_at': lastActivityAt?.toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
        'revoked_at': revokedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  bool get isRevoked => revokedAt != null;
}
