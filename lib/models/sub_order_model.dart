import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/agency_model.dart';
import 'package:travex/models/country_model.dart';
import 'package:travex/models/order_item_model.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/models/shop_model.dart';

/// `sub_orders`
class SubOrderModel {
  final int id;
  final int orderId;
  final int? storeId;
  final String? deliveryMode;
  final String? originCity;
  final int? originCountryId;
  final String? destinationCity;
  final String status;
  final DateTime? deadlineAt;
  final int? agencyId;
  final int? sellerProfileId;
  final ShopModel? store;
  final SellerProfileModel? sellerProfile;
  final AgencyModel? agency;
  final CountryModel? originCountry;
  final List<OrderItemModel> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SubOrderModel({
    required this.id,
    required this.orderId,
    this.storeId,
    this.deliveryMode,
    this.originCity,
    this.originCountryId,
    this.destinationCity,
    this.status = 'pending',
    this.deadlineAt,
    this.agencyId,
    this.sellerProfileId,
    this.store,
    this.sellerProfile,
    this.agency,
    this.originCountry,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory SubOrderModel.fromJson(Map<String, dynamic> json) => SubOrderModel(
        id: asInt(json['id']) ?? 0,
        orderId: asInt(json['order_id']) ?? 0,
        storeId: asInt(json['store_id']),
        deliveryMode: asString(json['delivery_mode']),
        originCity: asString(json['origin_city']),
        originCountryId: asInt(json['origin_country_id']),
        destinationCity: asString(json['destination_city']),
        status: asString(json['status']) ?? 'pending',
        deadlineAt: asDate(json['deadline_at']),
        agencyId: asInt(json['agency_id']),
        sellerProfileId: asInt(json['seller_profile_id']),
        store: asMap(json['store'] ?? json['shop']) != null
            ? ShopModel.fromJson(asMap(json['store'] ?? json['shop'])!)
            : null,
        sellerProfile: asMap(json['seller_profile']) != null
            ? SellerProfileModel.fromJson(asMap(json['seller_profile'])!)
            : null,
        agency: asMap(json['agency']) != null
            ? AgencyModel.fromJson(asMap(json['agency'])!)
            : null,
        originCountry: asMap(json['origin_country']) != null
            ? CountryModel.fromJson(asMap(json['origin_country'])!)
            : null,
        items: asList(json['items'] ?? json['order_items'], OrderItemModel.fromJson),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_id': orderId,
        'store_id': storeId,
        'delivery_mode': deliveryMode,
        'origin_city': originCity,
        'origin_country_id': originCountryId,
        'destination_city': destinationCity,
        'status': status,
        'deadline_at': deadlineAt?.toIso8601String(),
        'agency_id': agencyId,
        'seller_profile_id': sellerProfileId,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
