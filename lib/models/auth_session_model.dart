import 'package:travex/models/user_model.dart';

/// Session auth Sanctum (token + user).
/// Correspond à `personal_access_tokens` côté API + payload login/register.
class AuthSessionModel {
  final String token;
  final String tokenType;
  final UserModel user;
  final DateTime? expiresAt;

  const AuthSessionModel({
    required this.token,
    required this.user,
    this.tokenType = 'Bearer',
    this.expiresAt,
  });

  /// Accepte plusieurs formes Laravel courantes :
  /// `{ token, user }` / `{ access_token, user }` / `{ plainTextToken, user }`
  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'] ?? json['data'];
    final userJson = userRaw is Map<String, dynamic>
        ? userRaw
        : (userRaw is Map ? Map<String, dynamic>.from(userRaw) : null);

    if (userJson == null) {
      throw const FormatException('AuthSessionModel: champ user manquant');
    }

    final token = (json['token'] ??
            json['access_token'] ??
            json['plainTextToken'] ??
            json['plain_text_token'] ??
            '')
        .toString();

    if (token.isEmpty) {
      throw const FormatException('AuthSessionModel: token manquant');
    }

    return AuthSessionModel(
      token: token,
      tokenType: (json['token_type'] ?? 'Bearer').toString(),
      user: UserModel.fromJson(userJson),
      expiresAt: _asDate(json['expires_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'token_type': tokenType,
        'user': user.toJson(),
        if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
      };

  String get authorizationHeader => '$tokenType $token';

  AuthSessionModel copyWith({
    String? token,
    String? tokenType,
    UserModel? user,
    DateTime? expiresAt,
  }) {
    return AuthSessionModel(
      token: token ?? this.token,
      tokenType: tokenType ?? this.tokenType,
      user: user ?? this.user,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  static DateTime? _asDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}
