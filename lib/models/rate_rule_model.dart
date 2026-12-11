import 'package:travex/models/json_helpers.dart';

/// `rate_rules`
class RateRuleModel {
  final int id;
  final int rateTableId;
  final String serviceType;
  final String? zone;
  final num price;
  final String? unit;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const RateRuleModel({
    required this.id,
    required this.rateTableId,
    required this.serviceType,
    this.zone,
    required this.price,
    this.unit,
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory RateRuleModel.fromJson(Map<String, dynamic> json) => RateRuleModel(
        id: asInt(json['id']) ?? 0,
        rateTableId: asInt(json['rate_table_id']) ?? 0,
        serviceType: asString(json['service_type']) ?? '',
        zone: asString(json['zone']),
        price: asNum(json['price']) ?? 0,
        unit: asString(json['unit']),
        status: asString(json['status']) ?? 'active',
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'rate_table_id': rateTableId,
        'service_type': serviceType,
        'zone': zone,
        'price': price,
        'unit': unit,
        'status': status,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
