import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/country_codes.dart';

class CountrySelector extends StatelessWidget {
  final Map<String, String>? selected;
  final ValueChanged<Map<String, String>>? onChanged;
  final String label;
  final String hint;
  final bool showDialCode;

  const CountrySelector({
    super.key,
    this.selected,
    this.onChanged,
    this.label = 'Pays',
    this.hint = 'Choisir un pays',
    this.showDialCode = true,
  });

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CountrySheet(initial: selected),
    );
    if (result != null) onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final flag = selected?['flag'] ?? '🌍';
    final name = selected?['name'];
    final code = selected?['code'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TravexTypography.style(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: TravexColors.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onChanged == null ? null : () => _open(context),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Text(flag, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name == null
                          ? hint
                          : showDialCode && code != null
                              ? '$name ($code)'
                              : name,
                      style: TravexTypography.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: name == null
                            ? TravexColors.textMuted
                            : TravexColors.textMain,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: TravexColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CountrySheet extends StatefulWidget {
  final Map<String, String>? initial;

  const _CountrySheet({this.initial});

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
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

  void _filter(String q) {
    final query = q.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filtered = uniqueCountryCodes;
        return;
      }
      _filtered = uniqueCountryCodes.where((c) {
        return (c['name'] ?? '').toLowerCase().contains(query) ||
            (c['code'] ?? '').toLowerCase().contains(query);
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
              Text(
                'Choisir un pays',
                style: TravexTypography.style(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                autofocus: true,
                onChanged: _filter,
                style: TravexTypography.style(fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: 'Rechercher…',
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
                    final selected = c['code'] == widget.initial?['code'];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(c['flag'] ?? '🌍', style: const TextStyle(fontSize: 24)),
                      title: Text(
                        c['name'] ?? '',
                        style: TravexTypography.style(fontWeight: FontWeight.w700),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            c['code'] ?? '',
                            style: TravexTypography.style(
                              color: TravexColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: TravexColors.primary,
                              size: 20,
                            ),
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
