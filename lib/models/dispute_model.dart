import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/dispute_evidence_model.dart';
import 'package:travex/models/dispute_message_model.dart';

/// `disputes`
class DisputeModel {
  final int id;
  final int orderId;
  final int? subOrderId;
  final int openBy;
  final String reason;
  final String? description;
  final String status;
  final String? resolution;
  final int? resolvedBy;
  final DateTime? openedAt;
  final DateTime? resolvedAt;
  final List<DisputeMessageModel> messages;
  final List<DisputeEvidenceModel> evidence;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DisputeModel({
    required this.id,
    required this.orderId,
    this.subOrderId,
    required this.openBy,
    required this.reason,
    this.description,
    this.status = 'open',
    this.resolution,
    this.resolvedBy,
    this.openedAt,
    this.resolvedAt,
    this.messages = const [],
    this.evidence = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory DisputeModel.fromJson(Map<String, dynamic> json) => DisputeModel(
        id: asInt(json['id']) ?? 0,
        orderId: asInt(json['order_id']) ?? 0,
        subOrderId: asInt(json['sub_order_id']),
        openBy: asInt(json['open_by']) ?? 0,
        reason: asString(json['reason']) ?? '',
        description: asString(json['description']),
        status: asString(json['status']) ?? 'open',
        resolution: asString(json['resolution']),
        resolvedBy: asInt(json['resolved_by']),
        openedAt: asDate(json['opened_at']),
        resolvedAt: asDate(json['resolved_at']),
        messages: asList(
          json['messages'] ?? json['dispute_messages'],
          DisputeMessageModel.fromJson,
        ),
        evidence: asList(
          json['evidence'] ?? json['dispute_evidence'],
          DisputeEvidenceModel.fromJson,
        ),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_id': orderId,
        'sub_order_id': subOrderId,
        'open_by': openBy,
        'reason': reason,
        'description': description,
        'status': status,
        'resolution': resolution,
        'resolved_by': resolvedBy,
        'opened_at': openedAt?.toIso8601String(),
        'resolved_at': resolvedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
