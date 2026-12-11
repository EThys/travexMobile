import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';

/// `payments`
class PaymentModel {
  final int id;
  final int orderId;
  final String? provider;
  final String? providerReference;
  final num amount;
  final int currencyId;
  final String status;
  final DateTime? paidAt;
  final String? method;
  final String? phone;
  final CurrencyModel? currency;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const PaymentModel({
    required this.id,
    required this.orderId,
    this.provider,
    this.providerReference,
    required this.amount,
    required this.currencyId,
    this.status = 'pending',
    this.paidAt,
    this.method,
    this.phone,
    this.currency,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: asInt(json['id']) ?? 0,
        orderId: asInt(json['order_id']) ?? 0,
        provider: asString(json['provider']),
        providerReference: asString(json['provider_reference']),
        amount: asNum(json['amount']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        status: asString(json['status']) ?? 'pending',
        paidAt: asDate(json['paid_at']),
        method: asString(json['method']),
        phone: asString(json['phone']),
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_id': orderId,
        'provider': provider,
        'provider_reference': providerReference,
        'amount': amount,
        'currency_id': currencyId,
        'status': status,
        'paid_at': paidAt?.toIso8601String(),
        'method': method,
        'phone': phone,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };

  bool get isCompleted => status == 'completed' || paidAt != null;
}
