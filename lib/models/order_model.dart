import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/sub_order_model.dart';
import 'package:travex/models/user_address_model.dart';

/// `orders`
class OrderModel {
  final int id;
  final int buyerId;
  final int? quoteId;
  final num priceTotal;
  final String orderStatus;
  final String paymentStatus;
  final DateTime? validatedAt;
  final String orderNumber;
  final int currencyId;
  final int? addressId;
  final CurrencyModel? currency;
  final UserAddressModel? address;
  final List<SubOrderModel> subOrders;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderModel({
    required this.id,
    required this.buyerId,
    this.quoteId,
    required this.priceTotal,
    this.orderStatus = 'pending',
    this.paymentStatus = 'unpaid',
    this.validatedAt,
    required this.orderNumber,
    required this.currencyId,
    this.addressId,
    this.currency,
    this.address,
    this.subOrders = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: asInt(json['id']) ?? 0,
        buyerId: asInt(json['buyer_id']) ?? 0,
        quoteId: asInt(json['quote_id']),
        priceTotal: asNum(json['price_total']) ?? 0,
        orderStatus: asString(json['order_status']) ?? 'pending',
        paymentStatus: asString(json['payment_status']) ?? 'unpaid',
        validatedAt: asDate(json['validated_at']),
        orderNumber: asString(json['order_number']) ?? '',
        currencyId: asInt(json['currency_id']) ?? 0,
        addressId: asInt(json['address_id']),
        currency: asMap(json['currency']) != null
            ? CurrencyModel.fromJson(asMap(json['currency'])!)
            : null,
        address: asMap(json['address']) != null
            ? UserAddressModel.fromJson(asMap(json['address'])!)
            : null,
        subOrders: asList(
          json['sub_orders'] ?? json['subOrders'],
          SubOrderModel.fromJson,
        ),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'buyer_id': buyerId,
        'quote_id': quoteId,
        'price_total': priceTotal,
        'order_status': orderStatus,
        'payment_status': paymentStatus,
        'validated_at': validatedAt?.toIso8601String(),
        'order_number': orderNumber,
        'currency_id': currencyId,
        'address_id': addressId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  int get itemCount =>
      subOrders.fold(0, (s, so) => s + so.items.fold(0, (a, i) => a + i.quantity));
}
