import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/country_codes.dart';
import 'package:travex/utils/local_phone_formatter.dart';

class CountryCodePicker extends StatelessWidget {
  final Map<String, String> selected;
  final ValueChanged<Map<String, String>> onChanged;
  final bool compact;

  const CountryCodePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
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

    return Material(
      color: TravexColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(flag, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                code,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: TravexColors.textMain,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: TravexColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Indicatif à gauche et numéro local à droite.
class DialPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final Map<String, String> country;
  final ValueChanged<Map<String, String>> onCountry;

  const DialPhoneField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountry,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CountryCodePicker(selected: country, onChanged: onCountry),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            inputFormatters: const [LocalPhoneInputFormatter()],
            style: TravexTypography.style(fontSize: 18, fontWeight: FontWeight.w600),
            cursorColor: TravexColors.primaryDark,
            decoration: InputDecoration(
              hintText: 'Numéro',
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              hintStyle: TravexTypography.style(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFB0B6C0),
              ),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.border),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.border, width: 1.2),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: TravexColors.primaryDark, width: 2),
              ),
            ),
          ),
        ),
      ],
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

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
    _filtered = uniqueCountryCodes;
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
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: TravexColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Indicatif pays',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: TravexColors.textMain,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                onChanged: _onQuery,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un pays ou un indicatif',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final c = _filtered[index];
                    final selected = c['code'] == widget.initial['code'];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(c['flag'] ?? '🌍', style: const TextStyle(fontSize: 24)),
                      title: Text(
                        c['name'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: TravexColors.textMain,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c['code'] ?? '',
                            style: const TextStyle(
                              color: TravexColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.check_circle, color: TravexColors.primary, size: 20),
                          ],
                        ],
                      ),
                      onTap: () => Navigator.pop(context, c),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
