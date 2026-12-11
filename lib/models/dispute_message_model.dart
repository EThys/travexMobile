import 'package:travex/models/json_helpers.dart';

/// `dispute_messages` — note: migration typo `attachement`
class DisputeMessageModel {
  final int id;
  final int disputeId;
  final int userId;
  final String message;
  final String? attachment;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DisputeMessageModel({
    required this.id,
    required this.disputeId,
    required this.userId,
    required this.message,
    this.attachment,
    this.createdAt,
    this.updatedAt,
  });

  factory DisputeMessageModel.fromJson(Map<String, dynamic> json) => DisputeMessageModel(
        id: asInt(json['id']) ?? 0,
        disputeId: asInt(json['dispute_id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        message: asString(json['message']) ?? '',
        attachment: asString(json['attachement'] ?? json['attachment']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dispute_id': disputeId,
        'user_id': userId,
        'message': message,
        'attachement': attachment,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
