import 'package:travex/models/json_helpers.dart';

/// `payment_webhooks`
class PaymentWebhookModel {
  final int id;
  final int? paymentId;
  final String? eventReference;
  final String eventType;
  final Map<String, dynamic>? payload;
  final bool signatureValid;
  final DateTime? processedAt;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const PaymentWebhookModel({
    required this.id,
    this.paymentId,
    this.eventReference,
    required this.eventType,
    this.payload,
    this.signatureValid = false,
    this.processedAt,
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory PaymentWebhookModel.fromJson(Map<String, dynamic> json) => PaymentWebhookModel(
        id: asInt(json['id']) ?? 0,
        paymentId: asInt(json['payment_id']),
        eventReference: asString(json['event_reference']),
        eventType: asString(json['event_type']) ?? '',
        payload: asMap(json['payload']),
        signatureValid: asBool(json['signature_valid']),
        processedAt: asDate(json['processed_at']),
        status: asString(json['status']) ?? 'pending',
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'payment_id': paymentId,
        'event_reference': eventReference,
        'event_type': eventType,
        'payload': payload,
        'signature_valid': signatureValid,
        'processed_at': processedAt?.toIso8601String(),
        'status': status,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
