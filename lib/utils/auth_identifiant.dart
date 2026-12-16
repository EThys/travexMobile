/// Un chiffre bascule le champ en téléphone, une lettre ou un @ en e-mail.
/// Le numéro local n'affiche jamais de zéro initial : 0854434602 devient 854434602.
class ContactDraft {
  final String text;
  final bool isPhone;

  const ContactDraft({required this.text, required this.isPhone});
}

ContactDraft interpretContact(String raw) {
  if (RegExp(r'[A-Za-z@]').hasMatch(raw)) {
    return ContactDraft(text: raw, isPhone: false);
  }
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final local = digits.replaceFirst(RegExp(r'^0+'), '');
  return ContactDraft(text: local, isPhone: local.isNotEmpty);
}

/// Construit l'identifiant attendu par l'API de connexion (email ou téléphone + indicatif).
String buildLoginIdentifiant({
  required String contactTrimmed,
  required String countryCode,
  required bool isPhone,
}) {
  if (!isPhone) return contactTrimmed;

  var digits = contactTrimmed.replaceAll(RegExp(r'[^\d]'), '');
  digits = digits.replaceFirst(RegExp(r'^0+'), '');
  final code = countryCode;
  final codeDigits = code.replaceAll('+', '');

  if (digits.isEmpty) return code;
  if (digits.startsWith(codeDigits)) {
    return '+$digits';
  }
  if ((digits.startsWith('8') || digits.startsWith('9')) && digits.length == 9) {
    return '$code$digits';
  }
  return '$code$digits';
}

bool isLoginApiSuccess(dynamic responseData) {
  if (responseData is! Map) return false;
  final message = responseData['message']?.toString() ?? '';
  return message.toLowerCase().contains('réussie');
}
