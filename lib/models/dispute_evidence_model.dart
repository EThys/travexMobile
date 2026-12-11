import 'package:travex/models/json_helpers.dart';

/// `dispute_evidence`
class DisputeEvidenceModel {
  final int id;
  final int disputeId;
  final int userId;
  final String filePath;
  final String? description;
  final DateTime? createdAt;

  const DisputeEvidenceModel({
    required this.id,
    required this.disputeId,
    required this.userId,
    required this.filePath,
    this.description,
    this.createdAt,
  });

  factory DisputeEvidenceModel.fromJson(Map<String, dynamic> json) =>
      DisputeEvidenceModel(
        id: asInt(json['id']) ?? 0,
        disputeId: asInt(json['dispute_id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        filePath: asString(json['file_path']) ?? '',
        description: asString(json['description']),
        createdAt: asDate(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dispute_id': disputeId,
        'user_id': userId,
        'file_path': filePath,
        'description': description,
        'created_at': createdAt?.toIso8601String(),
      };
}
