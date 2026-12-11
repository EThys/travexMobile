import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';

/// `ledger_entries`
class LedgerEntryModel {
  final int id;
  final String reference;
  final int? orderId;
  final int? paymentId;
  final String accountName;
  final String entryType;
  final num amount;
  final int currencyId;
  final String? description;
  final DateTime? createdAt;
  final CurrencyModel? currency;

  const LedgerEntryModel({
    required this.id,
    required this.reference,
    this.orderId,
    this.paymentId,
    required this.accountName,
    required this.entryType,
    required this.amount,
    required this.currencyId,
    this.description,
    this.createdAt,
    this.currency,
  });

  factory LedgerEntryModel.fromJson(Map<String, dynamic> json) => LedgerEntryModel(
        id: asInt(json['id']) ?? 0,
        reference: asString(json['reference']) ?? '',
        orderId: asInt(json['order_id']),
        paymentId: asInt(json['payment_id']),
        accountName: asString(json['account_name']) ?? '',
        entryType: asString(json['entry_type']) ?? '',
        amount: asNum(json['amount']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        description: asString(json['description']),
        createdAt: asDate(json['created_at']),
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'order_id': orderId,
        'payment_id': paymentId,
        'account_name': accountName,
        'entry_type': entryType,
        'amount': amount,
        'currency_id': currencyId,
        'description': description,
        'created_at': createdAt?.toIso8601String(),
      };
}
