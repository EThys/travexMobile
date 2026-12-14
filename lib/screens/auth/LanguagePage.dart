import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/StockageKeys.dart';

class TravexLanguage {
  final String code;
  final String nativeName;
  final String label;
  final String flag;

  const TravexLanguage({
    required this.code,
    required this.nativeName,
    required this.label,
    required this.flag,
  });
}

const travexLanguages = <TravexLanguage>[
  TravexLanguage(
    code: 'fr',
    nativeName: 'Français',
    label: 'Langue principale',
    flag: '🇫🇷',
  ),
  TravexLanguage(
    code: 'en',
    nativeName: 'English',
    label: 'English',
    flag: '🇬🇧',
  ),
  TravexLanguage(
    code: 'ln',
    nativeName: 'Lingála',
    label: 'Lingala',
    flag: '🇨🇩',
  ),
  TravexLanguage(
    code: 'sw',
    nativeName: 'Kiswahili',
    label: 'Swahili',
    flag: '🇹🇿',
  ),
  TravexLanguage(
    code: 'pt',
    nativeName: 'Português',
    label: 'Portugais',
    flag: '🇵🇹',
  ),
];

class LanguagePage extends StatelessWidget {
  final String selectedCode;
  final ValueChanged<String> onSelected;
  final VoidCallback onContinue;

  const LanguagePage({
    super.key,
    required this.selectedCode,
    required this.onSelected,
    required this.onContinue,
  });

  Future<void> _continue() async {
    await GetStorage().write(StockageKeys.preferredLanguageKey, selectedCode);
    onContinue();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quelle langue\npréférez-vous ?',
            style: TravexTypography.style(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Travex s’adressera à vous dans cette langue.',
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: ListView.separated(
              itemCount: travexLanguages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final language = travexLanguages[index];
                final selected = language.code == selectedCode;
                return Material(
                  color: selected ? TravexColors.primaryDark : TravexColors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () => onSelected(language.code),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? TravexColors.primaryDark
                              : TravexColors.border,
                          width: selected ? 0 : 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(language.flag, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  language.nativeName,
                                  style: TravexTypography.style(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? TravexColors.white
                                        : TravexColors.textMain,
                                  ),
                                ),
                                Text(
                                  language.label,
                                  style: TravexTypography.style(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? TravexColors.white.withValues(alpha: 0.75)
                                        : TravexColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            color: selected
                                ? TravexColors.white
                                : TravexColors.border,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                _continue();
              },
              child: const Text('Suivant'),
            ),
          ),
        ],
      ),
    );
  }
}
