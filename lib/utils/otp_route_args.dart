/// Données transmises à l’écran OTP après une inscription réussie.
class OtpRouteArgs {
  final String phone;
  final String email;
  final String password;

  const OtpRouteArgs({
    required this.phone,
    required this.email,
    required this.password,
  });
}
