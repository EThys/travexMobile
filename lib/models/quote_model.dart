import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/quote_charge_model.dart';
import 'package:travex/models/quote_item_model.dart';

/// `quotes`
class QuoteModel {
  final int id;
  final int userId;
  final int currencyId;
  final num subtotal;
  final num serviceFees;
  final num logisticsFees;
  final num discount;
  final num total;
  final String status;
  final CurrencyModel? currency;
  final List<QuoteItemModel> items;
  final List<QuoteChargeModel> charges;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  const QuoteModel({
    required this.id,
    required this.userId,
    required this.currencyId,
    this.subtotal = 0,
    this.serviceFees = 0,
    this.logisticsFees = 0,
    this.discount = 0,
    this.total = 0,
    this.status = 'draft',
    this.currency,
    this.items = const [],
    this.charges = const [],
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) => QuoteModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        currencyId: asInt(json['currency_id']) ?? 0,
        subtotal: asNum(json['subtotal']) ?? 0,
        serviceFees: asNum(json['service_fees']) ?? 0,
        logisticsFees: asNum(json['logistics_fees']) ?? 0,
        discount: asNum(json['discount']) ?? 0,
        total: asNum(json['total']) ?? 0,
        status: asString(json['status']) ?? 'draft',
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        items: asList(json['items'] ?? json['quote_items'], QuoteItemModel.fromJson),
        charges: asList(
          json['charges'] ?? json['quote_charges'],
          QuoteChargeModel.fromJson,
        ),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
        deletedAt: asDate(json['deleted_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'currency_id': currencyId,
        'subtotal': subtotal,
        'service_fees': serviceFees,
        'logistics_fees': logisticsFees,
        'discount': discount,
        'total': total,
        'status': status,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      };
}
