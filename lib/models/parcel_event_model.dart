import 'package:travex/models/json_helpers.dart';

/// `parcel_events`
class ParcelEventModel {
  final int id;
  final int parcelId;
  final int? actorId;
  final String eventType;
  final String? location;
  final String? description;
  final String? proof;
  final DateTime? createdAt;

  const ParcelEventModel({
    required this.id,
    required this.parcelId,
    this.actorId,
    required this.eventType,
    this.location,
    this.description,
    this.proof,
    this.createdAt,
  });

  factory ParcelEventModel.fromJson(Map<String, dynamic> json) => ParcelEventModel(
        id: asInt(json['id']) ?? 0,
        parcelId: asInt(json['parcel_id']) ?? 0,
        actorId: asInt(json['actor_id']),
        eventType: asString(json['event_type']) ?? '',
        location: asString(json['location']),
        description: asString(json['description']),
        proof: asString(json['proof']),
        createdAt: asDate(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parcel_id': parcelId,
        'actor_id': actorId,
        'event_type': eventType,
        'location': location,
        'description': description,
        'proof': proof,
        'created_at': createdAt?.toIso8601String(),
      };
}
