import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/user_address_model.dart';

/// `pickup_missions`
class PickupMissionModel {
  final int id;
  final String missionNumber;
  final int sellerProfileId;
  final int? assignedAgentId;
  final int? pickupAddressId;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String status;
  final String? pickupNote;
  final String? failureReason;
  final int? parcelId;
  final String? proofOfPickup;
  final UserAddressModel? pickupAddress;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PickupMissionModel({
    required this.id,
    required this.missionNumber,
    required this.sellerProfileId,
    this.assignedAgentId,
    this.pickupAddressId,
    this.scheduledAt,
    this.startedAt,
    this.completedAt,
    this.status = 'pending',
    this.pickupNote,
    this.failureReason,
    this.parcelId,
    this.proofOfPickup,
    this.pickupAddress,
    this.createdAt,
    this.updatedAt,
  });

  factory PickupMissionModel.fromJson(Map<String, dynamic> json) => PickupMissionModel(
        id: asInt(json['id']) ?? 0,
        missionNumber: asString(json['mission_number']) ?? '',
        sellerProfileId: asInt(json['seller_profile_id']) ?? 0,
        assignedAgentId: asInt(json['assigned_agent_id']),
        pickupAddressId: asInt(json['pickup_address_id']),
        scheduledAt: asDate(json['scheduled_at']),
        startedAt: asDate(json['started_at']),
        completedAt: asDate(json['completed_at']),
        status: asString(json['status']) ?? 'pending',
        pickupNote: asString(json['pickup_note']),
        failureReason: asString(json['failure_reason']),
        parcelId: asInt(json['parcel_id']),
        proofOfPickup: asString(json['proof_of_pickup']),
        pickupAddress: asMap(json['pickup_address']) != null
            ? UserAddressModel.fromJson(asMap(json['pickup_address'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'mission_number': missionNumber,
        'seller_profile_id': sellerProfileId,
        'assigned_agent_id': assignedAgentId,
        'pickup_address_id': pickupAddressId,
        'scheduled_at': scheduledAt?.toIso8601String(),
        'started_at': startedAt?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'status': status,
        'pickup_note': pickupNote,
        'failure_reason': failureReason,
        'parcel_id': parcelId,
        'proof_of_pickup': proofOfPickup,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
