/// Payload login MovaGo : email ou téléphone + mot de passe.
class LoginRequestModel {
  final String identifier;
  final String password;
  final String deviceName;

  const LoginRequestModel({
    required this.identifier,
    required this.password,
    this.deviceName = 'Travex',
  });

  Map<String, dynamic> toJson() => {
        'identifier': identifier,
        'password': password,
        'device_name': deviceName,
      };
}
