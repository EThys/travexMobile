import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class AppDropdownItem<T> {
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;

  const AppDropdownItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });
}

class AppDropdown<T> extends StatelessWidget {
  final String? label;
  final String hint;
  final T? value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? errorText;

  const AppDropdown({
    super.key,
    this.label,
    this.hint = 'Sélectionner',
    required this.value,
    required this.items,
    this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TravexTypography.style(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          dropdownColor: TravexColors.white,
          borderRadius: BorderRadius.circular(16),
          style: TravexTypography.style(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: TravexColors.textMain,
          ),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item.value,
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (item.icon != null)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(
                              item.icon,
                              size: 18,
                              color: TravexColors.textMuted,
                            ),
                          ),
                        ),
                      TextSpan(
                        text: item.subtitle == null
                            ? item.label
                            : '${item.label} · ${item.subtitle}',
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TravexTypography.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: TravexColors.textMain,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
