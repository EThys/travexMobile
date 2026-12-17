import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/country_model.dart';

/// `user_addresses`
class UserAddressModel {
  final int id;
  final int userId;
  final int countryId;
  final String? phone;
  final String? label;
  final String? city;
  final String? commune;
  final String? quartier;
  final String? avenue;
  final String? houseNumber;
  final String? landmark;
  final DateTime? revokedAt;
  final double? latitude;
  final double? longitude;
  final bool isDefault;
  final CountryModel? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserAddressModel({
    required this.id,
    required this.userId,
    required this.countryId,
    this.phone,
    this.label,
    this.city,
    this.commune,
    this.quartier,
    this.avenue,
    this.houseNumber,
    this.landmark,
    this.revokedAt,
    this.latitude,
    this.longitude,
    this.isDefault = false,
    this.country,
    this.createdAt,
    this.updatedAt,
  });

  factory UserAddressModel.fromJson(Map<String, dynamic> json) {
    final countryMap = asMap(json['country']);
    return UserAddressModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        countryId: asInt(json['country_id']) ?? asInt(countryMap?['id']) ?? 0,
        phone: asString(json['phone']),
        label: asString(json['label']),
        city: asString(json['city']),
        commune: asString(json['commune']),
        quartier: asString(json['quartier']),
        avenue: asString(json['avenue']),
        houseNumber: asString(json['house_number']),
        landmark: asString(json['landmark']),
        revokedAt: asDate(json['revoked_at']),
        latitude: asDouble(json['latitude']),
        longitude: asDouble(json['longitude']),
        isDefault: asBool(json['is_default']),
        country: countryMap != null ? CountryModel.fromJson(countryMap) : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'country_id': countryId,
        'phone': phone,
        'label': label,
        'city': city,
        'commune': commune,
        'quartier': quartier,
        'avenue': avenue,
        'house_number': houseNumber,
        'landmark': landmark,
        'revoked_at': revokedAt?.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'is_default': isDefault,
        if (country != null) 'country': country!.toJson(),
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  String get summary {
    final parts = [
      avenue,
      houseNumber,
      quartier,
      commune,
      city,
      country?.name,
    ].where((e) => e != null && e.toString().trim().isNotEmpty);
    return parts.join(', ');
  }

  bool get isRevoked => revokedAt != null;
}
