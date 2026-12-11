import 'package:travex/models/json_helpers.dart';

/// `currencies`
class CurrencyModel {
  final int id;
  final String name;
  final num taux;
  final String symbol;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CurrencyModel({
    required this.id,
    required this.name,
    this.taux = 1,
    required this.symbol,
    this.createdAt,
    this.updatedAt,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) => CurrencyModel(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        taux: asNum(json['taux']) ?? 1,
        symbol: asString(json['symbol']) ?? '',
        createdAt: asDate(json['created_at']),
        updatedAt: asDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'taux': taux,
        'symbol': symbol,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
