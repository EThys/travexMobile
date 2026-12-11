import 'package:travex/models/json_helpers.dart';

/// `refunds`
class RefundModel {
  final int id;
  final int paymentId;
  final int orderId;
  final num amount;
  final String? reason;
  final String status;
  final int? approvedBy;
  final DateTime? refundedAt;
  final DateTime? validatedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RefundModel({
    required this.id,
    required this.paymentId,
    required this.orderId,
    required this.amount,
    this.reason,
    this.status = 'pending',
    this.approvedBy,
    this.refundedAt,
    this.validatedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory RefundModel.fromJson(Map<String, dynamic> json) => RefundModel(
        id: asInt(json['id']) ?? 0,
        paymentId: asInt(json['payment_id']) ?? 0,
        orderId: asInt(json['order_id']) ?? 0,
        amount: asNum(json['amount']) ?? 0,
        reason: asString(json['reason']),
        status: asString(json['status']) ?? 'pending',
        approvedBy: asInt(json['approved_by']),
        refundedAt: asDate(json['refunded_at']),
        validatedAt: asDate(json['validated_at']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'payment_id': paymentId,
        'order_id': orderId,
        'amount': amount,
        'reason': reason,
        'status': status,
        'approved_by': approvedBy,
        'refunded_at': refundedAt?.toIso8601String(),
        'validated_at': validatedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
