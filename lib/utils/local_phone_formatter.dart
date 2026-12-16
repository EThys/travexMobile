import 'package:flutter/services.dart';

/// Garde uniquement les chiffres et retire les zéros du début.
class LocalPhoneInputFormatter extends TextInputFormatter {
  const LocalPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final local = digits.replaceFirst(RegExp(r'^0+'), '');
    return TextEditingValue(
      text: local,
      selection: TextSelection.collapsed(offset: local.length),
    );
  }
}
