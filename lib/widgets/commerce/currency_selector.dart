import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class TravexCurrency {
  final String code;
  final String label;
  final String symbol;
  final String flag;

  const TravexCurrency({
    required this.code,
    required this.label,
    required this.symbol,
    required this.flag,
  });
}

const travexCurrencies = <TravexCurrency>[
  TravexCurrency(code: 'USD', label: 'Dollar US', symbol: '\$', flag: '🇺🇸'),
  TravexCurrency(code: 'CDF', label: 'Franc congolais', symbol: 'FC', flag: '🇨🇩'),
  TravexCurrency(code: 'EUR', label: 'Euro', symbol: '€', flag: '🇪🇺'),
  TravexCurrency(code: 'GBP', label: 'Livre sterling', symbol: '£', flag: '🇬🇧'),
  TravexCurrency(code: 'AED', label: 'Dirham EAU', symbol: 'د.إ', flag: '🇦🇪'),
  TravexCurrency(code: 'CNY', label: 'Yuan', symbol: '¥', flag: '🇨🇳'),
];

class CurrencySelector extends StatelessWidget {
  final String selectedCode;
  final ValueChanged<TravexCurrency>? onChanged;
  final bool compact;
  final String? label;

  const CurrencySelector({
    super.key,
    this.selectedCode = 'USD',
    this.onChanged,
    this.compact = false,
    this.label,
  });

  TravexCurrency get _selected => travexCurrencies.firstWhere(
        (c) => c.code == selectedCode,
        orElse: () => travexCurrencies.first,
      );

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<TravexCurrency>(
      context: context,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CurrencySheet(selectedCode: selectedCode),
    );
    if (result != null) {
      HapticFeedback.selectionClick();
      onChanged?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    if (compact) {
      return Material(
        color: TravexColors.surface,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onChanged == null ? null : () => _open(context),
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(selected.flag, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  selected.code,
                  style: TravexTypography.style(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: TravexColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      );
    }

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
                  Text(selected.flag, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.label,
                          style: TravexTypography.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${selected.code} · ${selected.symbol}',
                          style: TravexTypography.style(
                            fontSize: 12,
                            color: TravexColors.textMuted,
                          ),
                        ),
                      ],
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

class _CurrencySheet extends StatelessWidget {
  final String selectedCode;

  const _CurrencySheet({required this.selectedCode});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              'Devise',
              style: TravexTypography.style(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Les prix s’affichent dans la devise choisie.',
              style: TravexTypography.style(
                fontSize: 13,
                color: TravexColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            ...travexCurrencies.map((c) {
              final selected = c.code == selectedCode;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                title: Text(
                  c.label,
                  style: TravexTypography.style(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${c.code} · ${c.symbol}',
                  style: TravexTypography.style(
                    fontSize: 12,
                    color: TravexColors.textMuted,
                  ),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: TravexColors.primary,
                      )
                    : null,
                onTap: () => Navigator.pop(context, c),
              );
            }),
          ],
        ),
      ),
    );
  }
}
