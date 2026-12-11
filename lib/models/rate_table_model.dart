import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/rate_rule_model.dart';

/// `rate_tables`
class RateTableModel {
  final int id;
  final String name;
  final String version;
  final int currencyId;
  final String status;
  final DateTime? effectiveFrom;
  final DateTime? effectiveUntil;
  final DateTime? refundedAt;
  final DateTime? validatedAt;
  final CurrencyModel? currency;
  final List<RateRuleModel> rules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RateTableModel({
    required this.id,
    required this.name,
    this.version = '1.0',
    required this.currencyId,
    this.status = 'draft',
    this.effectiveFrom,
    this.effectiveUntil,
    this.refundedAt,
    this.validatedAt,
    this.currency,
    this.rules = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory RateTableModel.fromJson(Map<String, dynamic> json) => RateTableModel(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        version: asString(json['version']) ?? '1.0',
        currencyId: asInt(json['currency_id']) ?? 0,
        status: asString(json['status']) ?? 'draft',
        effectiveFrom: asDate(json['effective_from']),
        effectiveUntil: asDate(json['effective_until']),
        refundedAt: asDate(json['refunded_at']),
        validatedAt: asDate(json['validated_at']),
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        rules: asList(json['rules'] ?? json['rate_rules'], RateRuleModel.fromJson),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'currency_id': currencyId,
        'status': status,
        'effective_from': effectiveFrom?.toIso8601String(),
        'effective_until': effectiveUntil?.toIso8601String(),
        'refunded_at': refundedAt?.toIso8601String(),
        'validated_at': validatedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
