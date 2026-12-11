import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/parcel_model.dart';
import 'package:travex/models/user_address_model.dart';

/// `delivery_missions`
class DeliveryMissionModel {
  final int id;
  final int parcelId;
  final int? userId;
  final int? addressId;
  final DateTime? scheduledAt;
  final DateTime? deliveredAt;
  final String status;
  final String? proof;
  final String? failureReason;
  final UserAddressModel? address;
  final ParcelModel? parcel;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DeliveryMissionModel({
    required this.id,
    required this.parcelId,
    this.userId,
    this.addressId,
    this.scheduledAt,
    this.deliveredAt,
    this.status = 'pending',
    this.proof,
    this.failureReason,
    this.address,
    this.parcel,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryMissionModel.fromJson(Map<String, dynamic> json) =>
      DeliveryMissionModel(
        id: asInt(json['id']) ?? 0,
        parcelId: asInt(json['parcel_id']) ?? 0,
        userId: asInt(json['user_id']),
        addressId: asInt(json['address_id']),
        scheduledAt: asDate(json['scheduled_at']),
        deliveredAt: asDate(json['delivered_at']),
        status: asString(json['status']) ?? 'pending',
        proof: asString(json['proof']),
        failureReason: asString(json['failure_reason']),
        address: asMap(json['address']) != null
            ? UserAddressModel.fromJson(asMap(json['address'])!)
            : null,
        parcel: asMap(json['parcel']) != null
            ? ParcelModel.fromJson(asMap(json['parcel'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parcel_id': parcelId,
        'user_id': userId,
        'address_id': addressId,
        'scheduled_at': scheduledAt?.toIso8601String(),
        'delivered_at': deliveredAt?.toIso8601String(),
        'status': status,
        'proof': proof,
        'failure_reason': failureReason,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
