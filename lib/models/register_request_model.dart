/// Payload register MovaGo (`name`, `last_name`, `email`, `phone`, `password`).
class RegisterRequestModel {
  final String name;
  final String lastName;
  final String email;
  final String phone;
  final String password;
  final String passwordConfirmation;

  const RegisterRequestModel({
    required this.name,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}
