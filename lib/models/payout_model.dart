import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';

/// `payouts`
class PayoutModel {
  final int id;
  final int sellerProfileId;
  final num amount;
  final int currencyId;
  final String? providerReference;
  final String status;
  final DateTime? createdAt;
  final CurrencyModel? currency;

  const PayoutModel({
    required this.id,
    required this.sellerProfileId,
    required this.amount,
    required this.currencyId,
    this.providerReference,
    this.status = 'pending',
    this.createdAt,
    this.currency,
  });

  factory PayoutModel.fromJson(Map<String, dynamic> json) => PayoutModel(
        id: asInt(json['id']) ?? 0,
        sellerProfileId: asInt(json['seller_profile_id']) ?? 0,
        amount: asNum(json['amount']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        providerReference: asString(json['provider_reference']),
        status: asString(json['status']) ?? 'pending',
        createdAt: asDate(json['created_at']),
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'seller_profile_id': sellerProfileId,
        'amount': amount,
        'currency_id': currencyId,
        'provider_reference': providerReference,
        'status': status,
        'created_at': createdAt?.toIso8601String(),
      };
}
