import 'package:travex/models/json_helpers.dart';

/// `countries`
class CountryModel {
  final int id;
  final String name;
  final String? phoneCode;
  final String? flag;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CountryModel({
    required this.id,
    required this.name,
    this.phoneCode,
    this.flag,
    this.createdAt,
    this.updatedAt,
  });

  /// Code ISO à deux lettres, déduit du fichier drapeau (`cd.png`).
  String? get isoCode {
    final raw = flag?.trim().toLowerCase() ?? '';
    final match = RegExp(r'^([a-z]{2})').firstMatch(raw);
    return match?.group(1);
  }

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        phoneCode: asString(json['phone_code']),
        flag: asString(json['flag']),
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone_code': phoneCode,
        'flag': flag,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
