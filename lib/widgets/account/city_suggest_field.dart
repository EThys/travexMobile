import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/city_suggestions.dart';
import 'package:travex/utils/drc_communes.dart';

/// Champ ville : suggestions sous le champ pendant la saisie.
class CitySuggestField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const CitySuggestField({
    super.key,
    required this.controller,
    this.hint = 'Ville',
  });

  @override
  Widget build(BuildContext context) {
    return TypingSuggestField(
      controller: controller,
      hint: hint,
      options: CitySuggestions.cities,
    );
  }
}

/// Liste de suggestions collée au champ, visible pendant la frappe.
class TypingSuggestField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final List<String> options;
  final String? caption;

  const TypingSuggestField({
    super.key,
    required this.controller,
    required this.hint,
    required this.options,
    this.caption,
  });

  @override
  State<TypingSuggestField> createState() => _TypingSuggestFieldState();
}

class _TypingSuggestFieldState extends State<TypingSuggestField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    _focus.addListener(_refresh);
  }

  @override
  void didUpdateWidget(TypingSuggestField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focus.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<String> get _matches {
    if (!_focus.hasFocus) return const [];
    final query = DrcCommunes.loose(widget.controller.text);
    if (query.isEmpty) return const [];
    final exact = widget.options.any(
      (option) => DrcCommunes.loose(option) == query,
    );
    if (exact) return const [];
    final prefix = <String>[];
    final contains = <String>[];
    for (final option in widget.options) {
      final name = DrcCommunes.loose(option);
      if (name.isEmpty) continue;
      if (name.startsWith(query)) {
        prefix.add(option);
      } else if (name.contains(query)) {
        contains.add(option);
      }
    }
    prefix.sort((a, b) => a.length.compareTo(b.length));
    if (prefix.isNotEmpty) return prefix.take(5).toList();
    return contains.take(5).toList();
  }

  void _accept(String value) {
    HapticFeedback.selectionClick();
    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    final fieldStyle = TravexTypography.style(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: _focus,
          textCapitalization: TextCapitalization.words,
          style: fieldStyle,
          cursorColor: TravexColors.primaryDark,
          decoration: InputDecoration(
            hintText: widget.hint,
            filled: false,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            hintStyle: TravexTypography.style(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFB0B6C0),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TravexColors.border, width: 1.2),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TravexColors.primaryDark, width: 2),
            ),
          ),
        ),
        if (matches.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: TravexColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8EE)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120F172A),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    for (var i = 0; i < matches.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, thickness: 1, color: Color(0xFFF1F2F6)),
                      _SuggestionRow(
                        label: matches[i],
                        query: widget.controller.text,
                        caption: widget.caption,
                        onTap: () => _accept(matches[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final String label;
  final String query;
  final String? caption;
  final VoidCallback onTap;

  const _SuggestionRow({
    required this.label,
    required this.query,
    required this.onTap,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TravexColors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 18, color: Color(0xFF9AA3B2)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HighlightedLabel(label: label, query: query),
                    if ((caption ?? '').trim().isNotEmpty)
                      Text(
                        caption!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TravexTypography.style(
                          fontSize: 12,
                          color: TravexColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightedLabel extends StatelessWidget {
  final String label;
  final String query;

  const _HighlightedLabel({required this.label, required this.query});

  @override
  Widget build(BuildContext context) {
    final base = TravexTypography.style(fontSize: 15.5, fontWeight: FontWeight.w500);
    final needle = query.trim();
    final start = label.toLowerCase().indexOf(needle.toLowerCase());
    if (needle.isEmpty || start < 0) {
      return Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: base);
    }
    final end = start + needle.length;
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: label.substring(0, start)),
          TextSpan(
            text: label.substring(start, end),
            style: base.copyWith(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: label.substring(end)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
