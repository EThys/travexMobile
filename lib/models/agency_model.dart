import 'package:travex/models/json_helpers.dart';

/// `agencies`
class AgencyModel {
  final int id;
  final String name;
  final String? phone;
  final String? address;
  final String status;
  final String? email;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AgencyModel({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.status = 'active',
    this.email,
    this.createdAt,
    this.updatedAt,
  });

  factory AgencyModel.fromJson(Map<String, dynamic> json) => AgencyModel(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        phone: asString(json['phone']),
        address: asString(json['address']),
        status: asString(json['status']) ?? 'active',
        email: asString(json['email']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'status': status,
        'email': email,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  bool get isActive => status == 'active';
}
