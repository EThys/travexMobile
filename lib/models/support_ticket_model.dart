import 'package:travex/models/json_helpers.dart';

/// `support_tickets`
class SupportTicketModel {
  final int id;
  final int userId;
  final int? orderId;
  final String subject;
  final String? description;
  final String priority;
  final String status;
  final int? assignedTo;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SupportTicketModel({
    required this.id,
    required this.userId,
    this.orderId,
    required this.subject,
    this.description,
    this.priority = 'normal',
    this.status = 'open',
    this.assignedTo,
    this.createdAt,
    this.updatedAt,
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) => SupportTicketModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        orderId: asInt(json['order_id']),
        subject: asString(json['subject']) ?? '',
        description: asString(json['description']),
        priority: asString(json['priority']) ?? 'normal',
        status: asString(json['status']) ?? 'open',
        assignedTo: asInt(json['assigned_to']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'order_id': orderId,
        'subject': subject,
        'description': description,
        'priority': priority,
        'status': status,
        'assigned_to': assignedTo,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
