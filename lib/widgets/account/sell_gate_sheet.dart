import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class SellGateCheck {
  final String label;
  final bool ok;

  const SellGateCheck({required this.label, required this.ok});
}

/// Feuille affichée quand le bouton + ne peut pas encore ouvrir la vente.
class SellGateSheet extends StatelessWidget {
  final String title;
  final String message;
  final String actionLabel;
  final List<SellGateCheck> checks;

  const SellGateSheet({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.checks,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TravexTypography.style(
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          for (final check in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    check.ok
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    size: 22,
                    color: check.ok ? TravexColors.success : TravexColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      check.label,
                      style: TravexTypography.style(
                        fontWeight: FontWeight.w600,
                        color: check.ok
                            ? TravexColors.textMain
                            : TravexColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(actionLabel),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Plus tard'),
            ),
          ),
        ],
      ),
    );
  }
}
