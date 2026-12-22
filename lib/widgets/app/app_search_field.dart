import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class AppSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterTap;
  final bool autofocus;
  final bool showFilter;
  final bool readOnly;
  final VoidCallback? onTap;

  /// Vrai quand le champ est posé sur le vert de la barre.
  final bool onBrand;

  const AppSearchField({
    super.key,
    this.controller,
    this.hint = 'Rechercher sur Travex…',
    this.onChanged,
    this.onSubmitted,
    this.onFilterTap,
    this.autofocus = false,
    this.showFilter = false,
    this.onBrand = false,
    this.readOnly = false,
    this.onTap,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final onBrand = widget.onBrand;
    final ink = onBrand ? TravexColors.textMain : colors.text;
    final hint = onBrand ? TravexColors.textMuted : colors.muted;
    final field = onBrand ? TravexColors.white : colors.card;
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 48,
            decoration: BoxDecoration(
              color: field,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: onBrand
                    ? Colors.white
                    : colors.line,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: onBrand ? 0.08 : 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: TextField(
              controller: _controller,
              autofocus: widget.autofocus,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              style: TravexTypography.style(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
              cursorColor: TravexColors.primary,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TravexTypography.style(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: hint,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                prefixIcon: const Icon(
                  Iconsax.search_normal_1,
                  color: TravexColors.primary,
                  size: 20,
                ),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          widget.onChanged?.call('');
                        },
                        icon: Icon(
                          Iconsax.close_circle,
                          color: hint,
                          size: 18,
                        ),
                      ),
              ),
            ),
          ),
        ),
        if (widget.showFilter) ...[
          const SizedBox(width: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: onBrand ? TravexColors.white : TravexColors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onFilterTap,
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Iconsax.setting_4,
                    color: onBrand ? TravexColors.primary : TravexColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
