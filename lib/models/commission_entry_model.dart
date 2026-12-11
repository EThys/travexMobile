import 'package:travex/models/json_helpers.dart';

/// `commission_entries`
class CommissionEntryModel {
  final int id;
  final int subOrderId;
  final int sellerProfileId;
  final num orderAmount;
  final num commissionRate;
  final num commissionAmount;
  final num sellerAmount;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const CommissionEntryModel({
    required this.id,
    required this.subOrderId,
    required this.sellerProfileId,
    required this.orderAmount,
    required this.commissionRate,
    required this.commissionAmount,
    required this.sellerAmount,
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory CommissionEntryModel.fromJson(Map<String, dynamic> json) =>
      CommissionEntryModel(
        id: asInt(json['id']) ?? 0,
        subOrderId: asInt(json['sub_order_id']) ?? 0,
        sellerProfileId: asInt(json['seller_profile_id']) ?? 0,
        orderAmount: asNum(json['order_amount']) ?? 0,
        commissionRate: asNum(json['commission_rate']) ?? 0,
        commissionAmount: asNum(json['commission_amount']) ?? 0,
        sellerAmount: asNum(json['seller_amount']) ?? 0,
        status: asString(json['status']) ?? 'pending',
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'sub_order_id': subOrderId,
        'seller_profile_id': sellerProfileId,
        'order_amount': orderAmount,
        'commission_rate': commissionRate,
        'commission_amount': commissionAmount,
        'seller_amount': sellerAmount,
        'status': status,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
