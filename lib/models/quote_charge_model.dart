import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';

/// `quote_charges`
class QuoteChargeModel {
  final int id;
  final int quoteId;
  final String chargeType;
  final String? description;
  final num amount;
  final int currencyId;
  final CurrencyModel? currency;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const QuoteChargeModel({
    required this.id,
    required this.quoteId,
    required this.chargeType,
    this.description,
    required this.amount,
    required this.currencyId,
    this.currency,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory QuoteChargeModel.fromJson(Map<String, dynamic> json) => QuoteChargeModel(
        id: asInt(json['id']) ?? 0,
        quoteId: asInt(json['quote_id']) ?? 0,
        chargeType: asString(json['charge_type']) ?? '',
        description: asString(json['description']),
        amount: asNum(json['amount']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'quote_id': quoteId,
        'charge_type': chargeType,
        'description': description,
        'amount': amount,
        'currency_id': currencyId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
