import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/agency_model.dart';
import 'package:travex/models/parcel_event_model.dart';

/// `parcels`
class ParcelModel {
  final int id;
  final String trackingNumber;
  final int? subOrderId;
  final int orderId;
  final int? agencyId;
  final String? pickupCode;
  final num? weight;
  final num? length;
  final num? width;
  final num? height;
  final String? conditionNotes;
  final String status;
  final DateTime? receivedAt;
  final AgencyModel? agency;
  final List<ParcelEventModel> events;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ParcelModel({
    required this.id,
    required this.trackingNumber,
    this.subOrderId,
    required this.orderId,
    this.agencyId,
    this.pickupCode,
    this.weight,
    this.length,
    this.width,
    this.height,
    this.conditionNotes,
    this.status = 'created',
    this.receivedAt,
    this.agency,
    this.events = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory ParcelModel.fromJson(Map<String, dynamic> json) => ParcelModel(
        id: asInt(json['id']) ?? 0,
        trackingNumber: asString(json['tracking_number']) ?? '',
        subOrderId: asInt(json['sub_order_id']),
        orderId: asInt(json['order_id']) ?? 0,
        agencyId: asInt(json['agency_id']),
        pickupCode: asString(json['pickup_code']),
        weight: asNum(json['weight']),
        length: asNum(json['length']),
        width: asNum(json['width']),
        height: asNum(json['height']),
        conditionNotes: asString(json['condition_notes']),
        status: asString(json['status']) ?? 'created',
        receivedAt: asDate(json['received_at']),
        agency: asMap(json['agency']) != null
            ? AgencyModel.fromJson(asMap(json['agency'])!)
            : null,
        events: asList(
          json['events'] ?? json['parcel_events'],
          ParcelEventModel.fromJson,
        ),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tracking_number': trackingNumber,
        'sub_order_id': subOrderId,
        'order_id': orderId,
        'agency_id': agencyId,
        'pickup_code': pickupCode,
        'weight': weight,
        'length': length,
        'width': width,
        'height': height,
        'condition_notes': conditionNotes,
        'status': status,
        'received_at': receivedAt?.toIso8601String(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
