import 'package:flutter/material.dart';
import 'package:travex/utils/auth_identifiant.dart';
import 'package:travex/utils/local_phone_formatter.dart';
import 'package:travex/widgets/auth/country_code_picker.dart';

/// Un seul champ : une lettre ouvre l'e-mail, un chiffre ouvre le téléphone.
class ContactIdentifiantField extends StatefulWidget {
  final TextEditingController controller;
  final bool isPhone;
  final ValueChanged<bool> onPhoneChanged;
  final Map<String, String> country;
  final ValueChanged<Map<String, String>> onCountryChanged;

  const ContactIdentifiantField({
    super.key,
    required this.controller,
    required this.isPhone,
    required this.onPhoneChanged,
    required this.country,
    required this.onCountryChanged,
  });

  @override
  State<ContactIdentifiantField> createState() => _ContactIdentifiantFieldState();
}

class _ContactIdentifiantFieldState extends State<ContactIdentifiantField> {
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(ContactIdentifiantField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    if (_syncing) return;
    final raw = widget.controller.text;
    final next = interpretContact(raw);
    if (next.text != raw) {
      _syncing = true;
      widget.controller.value = TextEditingValue(
        text: next.text,
        selection: TextSelection.collapsed(offset: next.text.length),
      );
      _syncing = false;
    }
    if (next.isPhone != widget.isPhone) {
      widget.onPhoneChanged(next.isPhone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = !widget.isPhone &&
        RegExp(r'[A-Za-z@]').hasMatch(widget.controller.text);
    return IntrinsicHeight(
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.isPhone)
          CountryCodePicker(
            selected: widget.country,
            onChanged: widget.onCountryChanged,
          )
        else
          const SizedBox.shrink(),
        if (widget.isPhone) const SizedBox(width: 10) else const SizedBox.shrink(),
        Expanded(
          child: TextField(
            key: const ValueKey('contact-identifiant'),
            controller: widget.controller,
            keyboardType: widget.isPhone
                ? TextInputType.phone
                : email
                    ? TextInputType.emailAddress
                    : TextInputType.text,
            autocorrect: false,
            inputFormatters: widget.isPhone
                ? const [LocalPhoneInputFormatter()]
                : null,
            decoration: InputDecoration(
              hintText: widget.isPhone
                  ? 'Numéro de téléphone'
                  : email
                      ? 'Adresse e-mail'
                      : 'E-mail ou numéro',
              prefixIcon:
                  email ? const Icon(Icons.mail_outline_rounded) : null,
            ),
          ),
        ),
      ],
      ),
    );
  }
}
