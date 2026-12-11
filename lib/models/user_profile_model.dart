import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/country_model.dart';

/// `user_profiles`
class UserProfileModel {
  final int id;
  final int userId;
  final DateTime? dateOfBirth;
  final String? gender;
  final int? countryId;
  final String? city;
  final String preferredLanguage;
  final CountryModel? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfileModel({
    required this.id,
    required this.userId,
    this.dateOfBirth,
    this.gender,
    this.countryId,
    this.city,
    this.preferredLanguage = 'fr',
    this.country,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) => UserProfileModel(
        id: asInt(json['id']) ?? 0,
        userId: asInt(json['user_id']) ?? 0,
        dateOfBirth: asDate(json['date_of_birth']),
        gender: asString(json['gender']),
        countryId: asInt(json['country_id']),
        city: asString(json['city']),
        preferredLanguage: asString(json['preferred_language']) ?? 'fr',
        country: asMap(json['country']) != null
            ? CountryModel.fromJson(asMap(json['country'])!)
            : null,
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'date_of_birth': dateOfBirth?.toIso8601String(),
        'gender': gender,
        'country_id': countryId,
        'city': city,
        'preferred_language': preferredLanguage,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
