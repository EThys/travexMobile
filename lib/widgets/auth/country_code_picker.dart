import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/utils/local_phone_formatter.dart';

/// Indicatif placé dans le champ : drapeau, code, puis le numéro local.
class CountryCodePicker extends StatelessWidget {
  final Map<String, String> selected;
  final ValueChanged<Map<String, String>> onChanged;

  const CountryCodePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CountryPickerSheet(initial: selected),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final flag = selected['flag'] ?? '🌍';
    final code = selected['code'] ?? '+243';

    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(left: 4, right: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 4),
            Text(
              code,
              style: TravexTypography.style(
                fontWeight: FontWeight.w800,
                color: TravexColors.textMain,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: TravexColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

/// Champ téléphone unique : l’indicatif est dans le préfixe.
class DialPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final Map<String, String> country;
  final ValueChanged<Map<String, String>> onCountry;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool filled;

  const DialPhoneField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountry,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final prefix = CountryCodePicker(selected: country, onChanged: onCountry);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      inputFormatters: const [LocalPhoneInputFormatter()],
      onSubmitted: onSubmitted,
      style: TravexTypography.style(
        fontSize: filled ? 16 : 18,
        fontWeight: FontWeight.w600,
      ),
      cursorColor: TravexColors.primaryDark,
      decoration: InputDecoration(
        hintText: 'Numéro sans l’indicatif',
        filled: filled,
        prefixIcon: prefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        contentPadding: EdgeInsets.symmetric(
          vertical: filled ? 16 : 14,
          horizontal: filled ? 12 : 0,
        ),
        hintStyle: TravexTypography.style(
          fontSize: filled ? 15 : 18,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFB0B6C0),
        ),
        border: filled
            ? null
            : const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.border),
              ),
        enabledBorder: filled
            ? null
            : const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.border, width: 1.2),
              ),
        focusedBorder: filled
            ? null
            : const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.primaryDark, width: 2),
              ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final Map<String, String> initial;

  const _CountryPickerSheet({required this.initial});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  late final TextEditingController _search;
  late List<Map<String, String>> _filtered;
  late Map<String, String> _picked;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
    _filtered = uniqueCountryCodes;
    _picked = widget.initial;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String q) {
    final query = q.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filtered = uniqueCountryCodes;
        return;
      }
      _filtered = uniqueCountryCodes.where((c) {
        final name = (c['name'] ?? '').toLowerCase();
        final code = (c['code'] ?? '').toLowerCase();
        return name.contains(query) || code.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TravexColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Indicatif téléphonique',
                style: TravexTypography.style(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choisissez le pays de votre numéro.',
                style: TravexTypography.style(color: TravexColors.textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un pays',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final country = _filtered[index];
                    final selected = country['code'] == _picked['code'] &&
                        country['name'] == _picked['name'];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(
                        country['flag'] ?? '🌍',
                        style: const TextStyle(fontSize: 22),
                      ),
                      title: Text(
                        country['name'] ?? '',
                        style: TravexTypography.style(fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        country['code'] ?? '',
                        style: TravexTypography.style(
                          fontWeight: FontWeight.w800,
                          color: TravexColors.primaryDark,
                        ),
                      ),
                      selected: selected,
                      onTap: () => setState(() => _picked = country),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _picked),
                  child: const Text('Valider'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
