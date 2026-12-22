import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/controllers/CatalogBrowseCtrl.dart';
import 'package:travex/controllers/CatalogCtrl.dart';
import 'package:travex/controllers/ProductCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/app/app_dropdown.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';

/// Création ou modification d'un produit, en trois étapes.
///
/// La publication se fait ensuite, dès qu'une photo est ajoutée.
class ProductFormPage extends StatefulWidget {
  final ProductModel? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  List<ShopModel> _shops = const [];
  List<CategoryModel> _categories = const [];
  List<CurrencyModel> _currencies = const [];
  int? _shopId;
  int? _categoryId;
  int? _currencyId;
  String? _condition;
  int _step = 0;
  bool _loading = true;
  bool _saving = false;

  bool get _editing => widget.product != null;
  double get _progress => (_step + 1) / 3;
  bool get _identityReady =>
      _titleCtrl.text.trim().isNotEmpty && _shopId != null;
  bool get _priceReady {
    final price = num.tryParse(_priceCtrl.text.trim().replaceAll(',', '.'));
    return price != null && price >= 0 && _currencyId != null;
  }

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _titleCtrl.text = product.title;
      _priceCtrl.text = product.price.toString();
      _aboutCtrl.text = product.description ?? '';
      _countryCtrl.text = product.originCountry ?? '';
      _cityCtrl.text = product.originCity ?? '';
      _weightCtrl.text = product.weight?.toString() ?? '';
      _shopId = product.shopId == 0 ? null : product.shopId;
      _categoryId = product.categoryId;
      _currencyId = product.currencyId == 0 ? null : product.currencyId;
      _condition = product.condition;
    }
    for (final controller in [_titleCtrl, _priceCtrl]) {
      controller.addListener(_refresh);
    }
    _load();
  }

  Future<void> _load() async {
    final shops = await ShopCtrl().list();
    final categories = await CatalogBrowseCtrl().categories();
    final currencies = await CatalogCtrl().currencies();
    if (!mounted) return;
    final currentShopId = widget.product?.shopId;
    setState(() {
      _shops = (shops.data ?? [])
          .where((shop) => shop.status == 'active' || shop.id == currentShopId)
          .toList();
      _categories = categories.data ?? [];
      _currencies = currencies.data ?? [];
      _shopId ??= _shops.isEmpty ? null : _shops.first.id;
      _currencyId ??= _currencies.isEmpty ? null : _currencies.first.id;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final controller in [_titleCtrl, _priceCtrl]) {
      controller.removeListener(_refresh);
    }
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _aboutCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final title = _titleCtrl.text.trim();
    final price = num.tryParse(_priceCtrl.text.trim().replaceAll(',', '.'));
    if (title.isEmpty || price == null || _shopId == null || _currencyId == null) {
      AppToast.show(
        context,
        message: 'Le titre, le prix, la boutique et la devise sont obligatoires.',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _saving = true);
    final payload = <String, dynamic>{
      'shop_id': _shopId,
      'title': title,
      'price': price,
      'currency_id': _currencyId,
      'category_id': _categoryId,
      'description': _empty(_aboutCtrl.text),
      'condition': _condition,
      'origin_country': _empty(_countryCtrl.text),
      'origin_city': _empty(_cityCtrl.text),
      'weight': num.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')),
    };
    final result = _editing
        ? await ProductCtrl().update(widget.product!.id, payload)
        : await ProductCtrl().create(payload);
    if (!mounted) return;
    setState(() => _saving = false);
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (!result.success || result.data == null) return;
    Navigator.of(context).pop(_editing ? true : result.data);
  }

  String? _empty(String raw) {
    final value = raw.trim();
    return value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          bottom: false,
          child: _loading
              ? const FormShimmer(lines: 4)
              : Column(
                  children: [
                    LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      backgroundColor: TravexColors.surface,
                      color: TravexColors.primaryDark,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _back,
                        icon: const Icon(Icons.arrow_back_rounded, size: 26),
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: KeyedSubtree(
                          key: ValueKey(_step),
                          child: switch (_step) {
                            0 => _identityStep(),
                            1 => _priceStep(),
                            _ => _detailsStep(),
                          },
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _identityStep() {
    return _ProductStep(
      title: _editing ? 'Le produit' : 'Nouveau produit',
      subtitle: 'Choisissez une boutique active et donnez un titre clair.',
      primaryLabel: 'Suivant',
      enabled: _identityReady,
      onPrimary: () => _goTo(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_shops.isEmpty)
            Text(
              'Aucune boutique active. Activez une boutique avant de publier.',
              style: TravexTypography.style(
                color: TravexColors.textMuted,
                height: 1.4,
              ),
            )
          else
            for (final shop in _shops)
              _ChoiceTile(
                label: shop.name,
                selected: shop.id == _shopId,
                onTap: () => setState(() => _shopId = shop.id),
              ),
          const SizedBox(height: 12),
          _ProductLine(
            controller: _titleCtrl,
            hint: 'Titre',
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
          ),
        ],
      ),
    );
  }

  Widget _priceStep() {
    return _ProductStep(
      title: 'Le prix',
      subtitle: 'Le prix, la devise, la catégorie et l’état.',
      primaryLabel: 'Suivant',
      enabled: _priceReady,
      onPrimary: () => _goTo(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductLine(
            controller: _priceCtrl,
            hint: 'Prix',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 18),
          if (_currencies.isEmpty)
            Text(
              'Aucune devise disponible pour le moment.',
              style: TravexTypography.style(color: TravexColors.textMuted),
            )
          else
            AppDropdown<int>(
              label: 'Devise',
              hint: 'Choisir une devise',
              value: _currencies.any((item) => item.id == _currencyId)
                  ? _currencyId
                  : null,
              items: [
                for (final currency in _currencies)
                  AppDropdownItem(
                    value: currency.id,
                    label: '${currency.name} (${currency.symbol})',
                  ),
              ],
              onChanged: (value) => setState(() => _currencyId = value),
            ),
          const SizedBox(height: 16),
          AppDropdown<int>(
            label: 'Catégorie',
            hint: 'Sans catégorie',
            value: _categories.any((item) => item.id == _categoryId)
                ? _categoryId
                : 0,
            items: [
              const AppDropdownItem(value: 0, label: 'Sans catégorie'),
              for (final category in _categories)
                AppDropdownItem(value: category.id, label: category.name),
            ],
            onChanged: (value) => setState(
              () => _categoryId = value == null || value == 0 ? null : value,
            ),
          ),
          if (_categories.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Aucune catégorie n’est disponible pour le moment.',
                style: TravexTypography.style(
                  fontSize: 12,
                  color: TravexColors.textMuted,
                ),
              ),
            ),
          const SizedBox(height: 16),
          AppDropdown<String>(
            label: 'État',
            hint: 'Choisir l’état',
            value: const ['Neuf', 'Occasion'].contains(_condition)
                ? _condition
                : null,
            items: const [
              AppDropdownItem(value: 'Neuf', label: 'Neuf'),
              AppDropdownItem(value: 'Occasion', label: 'Occasion'),
            ],
            onChanged: (value) => setState(() => _condition = value),
          ),
        ],
      ),
    );
  }

  Widget _detailsStep() {
    return _ProductStep(
      title: 'Les détails',
      subtitle:
          'Description, origine et poids. Vous pourrez ajouter les photos juste après.',
      primaryLabel: _editing ? 'Enregistrer' : 'Continuer',
      enabled: _identityReady && _priceReady && !_saving,
      loading: _saving,
      onPrimary: _save,
      child: Column(
        children: [
          _ProductLine(
            controller: _aboutCtrl,
            hint: 'Description',
            textCapitalization: TextCapitalization.sentences,
            maxLines: 4,
          ),
          _ProductLine(
            controller: _countryCtrl,
            hint: 'Pays d’origine',
            textCapitalization: TextCapitalization.words,
          ),
          _ProductLine(
            controller: _cityCtrl,
            hint: 'Ville d’origine',
            textCapitalization: TextCapitalization.words,
          ),
          _ProductLine(
            controller: _weightCtrl,
            hint: 'Poids en kg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    );
  }
}

class _ProductStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;

  const _ProductStep({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.primaryLabel,
    required this.enabled,
    required this.onPrimary,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, 8, 28, 16 + bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(child: SingleChildScrollView(child: child)),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: enabled ? onPrimary : null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFE7E9EE),
                disabledForegroundColor: TravexColors.textMuted,
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: TravexColors.white,
                      ),
                    )
                  : Text(primaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductLine extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final int maxLines;

  const _ProductLine({
    required this.controller,
    required this.hint,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TravexTypography.style(fontSize: 18, fontWeight: FontWeight.w600),
      cursorColor: TravexColors.primaryDark,
      decoration: InputDecoration(
        hintText: hint,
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
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? const Color(0xFFE7F6F4) : TravexColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TravexTypography.style(
                      fontWeight: FontWeight.w700,
                      color: TravexColors.primaryDark,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_rounded, color: TravexColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
