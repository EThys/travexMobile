import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:travex/controllers/AddressCtrl.dart';
import 'package:travex/models/country_model.dart';
import 'package:travex/models/user_address_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/drc_communes.dart';
import 'package:travex/widgets/account/city_suggest_field.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';

class AddressFormArgs {
  final UserAddressModel? address;
  final bool isFirstAddress;

  const AddressFormArgs({
    this.address,
    this.isFirstAddress = false,
  });
}

class AddressFormPage extends StatefulWidget {
  final UserAddressModel? address;
  final bool isFirstAddress;

  const AddressFormPage({
    super.key,
    this.address,
    this.isFirstAddress = false,
  });

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> with WidgetsBindingObserver {
  final _pageController = PageController();
  final _ctrl = AddressCtrl();
  final _labelCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _communeCtrl = TextEditingController();
  final _quartierCtrl = TextEditingController();
  final _avenueCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  static const _presets = <_PlaceKind>[
    _PlaceKind('Maison', Icons.home_rounded),
    _PlaceKind('Bureau', Icons.work_rounded),
    _PlaceKind('Famille', Icons.family_restroom_rounded),
  ];

  List<CountryModel> _countries = [];
  CountryModel? _country;
  int _step = 0;
  double? _latitude;
  double? _longitude;
  bool _loadingCountries = true;
  bool _locating = false;
  bool _saving = false;
  bool _isDefault = false;
  bool _userChoseCountry = false;
  Placemark? _detectedPlace;
  String? _countryError;

  bool get _editing => widget.address != null;
  bool get _lockedDefault =>
      widget.isFirstAddress || (widget.address?.isDefault ?? false);

  bool get _placeReady => _country != null && _country!.id != 0 && _cityCtrl.text.trim().isNotEmpty;

  bool get _detailReady => [
        _communeCtrl.text,
        _quartierCtrl.text,
        _avenueCtrl.text,
      ].any((v) => v.trim().isNotEmpty);

  bool get _phoneReady {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return true;
    return RegExp(r'^\+?[0-9\s().-]{7,20}$').hasMatch(phone);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    for (final controller in [
      _cityCtrl,
      _communeCtrl,
      _quartierCtrl,
      _avenueCtrl,
      _phoneCtrl,
      _labelCtrl,
    ]) {
      controller.addListener(_refresh);
    }
    final current = widget.address;
    if (current != null) {
      _labelCtrl.text = current.label ?? '';
      _cityCtrl.text = current.city ?? '';
      _communeCtrl.text = current.commune ?? '';
      _quartierCtrl.text = current.quartier ?? '';
      _avenueCtrl.text = current.avenue ?? '';
      _numberCtrl.text = current.houseNumber ?? '';
      _landmarkCtrl.text = current.landmark ?? '';
      _phoneCtrl.text = current.phone ?? '';
      _latitude = current.latitude;
      _longitude = current.longitude;
      _isDefault = current.isDefault;
      _country = current.country;
    } else {
      _labelCtrl.text = 'Maison';
      _isDefault = widget.isFirstAddress;
    }
    _bootstrap();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _autoLocateIfAllowed();
  }

  Future<void> _bootstrap() async {
    final cached = await _ctrl.cachedCountries();
    if (!mounted) return;
    setState(() => _applyCountries(cached, fromCache: true));
    await Future.wait([
      _loadCountries(),
      _autoLocateIfAllowed(),
    ]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final controller in [
      _cityCtrl,
      _communeCtrl,
      _quartierCtrl,
      _avenueCtrl,
      _phoneCtrl,
      _labelCtrl,
    ]) {
      controller.removeListener(_refresh);
    }
    _pageController.dispose();
    _labelCtrl.dispose();
    _cityCtrl.dispose();
    _communeCtrl.dispose();
    _quartierCtrl.dispose();
    _avenueCtrl.dispose();
    _numberCtrl.dispose();
    _landmarkCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCountries() async {
    final result = await _ctrl.countries();
    if (!mounted) return;
    setState(() {
      _loadingCountries = false;
      if (result.success) {
        _applyCountries(result.data ?? []);
      } else if (_countries.isEmpty) {
        _countryError = result.message;
      }
    });
  }

  void _applyCountries(List<CountryModel> countries, {bool fromCache = false}) {
    _countries = countries;
    final currentId = _country?.id ?? widget.address?.countryId ?? 0;
    if (currentId != 0) {
      _country = countries.where((c) => c.id == currentId).firstOrNull ?? _country;
    }
    _country ??= _preferredCountry(countries);
    if (countries.isNotEmpty) _countryError = null;
    _loadingCountries = fromCache && countries.isEmpty;
    final detected = _detectedPlace;
    if (detected != null) _applyPlace(detected, overwrite: false);
  }

  CountryModel? _preferredCountry(List<CountryModel> countries) {
    for (final country in countries) {
      if (country.phoneCode == '+243') return country;
    }
    if (countries.isEmpty) return null;
    return countries.first;
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _pickCountry() async {
    if (_countries.isEmpty) return;
    final picked = await showModalBottomSheet<CountryModel>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CountrySheet(countries: _countries, selected: _country),
    );
    if (picked != null) {
      setState(() {
        _country = picked;
        _userChoseCountry = true;
      });
    }
  }

  Map<String, dynamic> _payload() {
    String? text(TextEditingController c) {
      final value = c.text.trim();
      return value.isEmpty ? null : value;
    }

    return {
      'country_id': _country!.id,
      'label': text(_labelCtrl) ?? 'Maison',
      'city': text(_cityCtrl),
      'commune': text(_communeCtrl),
      'quartier': text(_quartierCtrl),
      'avenue': text(_avenueCtrl),
      'house_number': text(_numberCtrl),
      'landmark': text(_landmarkCtrl),
      'phone': text(_phoneCtrl),
      'latitude': _latitude,
      'longitude': _longitude,
      'is_default': _lockedDefault || _isDefault,
    };
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_placeReady || !_detailReady || !_phoneReady || _saving) return;
    setState(() => _saving = true);
    final payload = _payload();
    final result = _editing
        ? await _ctrl.update(widget.address!.id, payload)
        : await _ctrl.create(payload);
    if (!mounted) return;
    setState(() => _saving = false);
    _toast(
      result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) Navigator.of(context).pop(true);
  }

  Future<void> _autoLocateIfAllowed() async {
    if (_editing || _locating) return;
    if (_cityCtrl.text.trim().isNotEmpty && _latitude != null) return;
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled || !mounted) return;
    final permission = await Geolocator.checkPermission();
    final granted = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (!granted || !mounted) return;
    await _detectLocation(ask: false);
  }

  Future<void> _detectLocation({bool ask = true}) async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (ask) {
          _toast(
            'Activez la localisation, ou remplissez le pays et la ville.',
            kind: AppToastKind.warning,
          );
          await Geolocator.openLocationSettings();
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && ask) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (ask) {
          _toast(
            'Autorisez la localisation dans les réglages du téléphone.',
            kind: AppToastKind.warning,
          );
          await Geolocator.openAppSettings();
        }
        return;
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        if (ask) {
          _toast(
            'Autorisez la localisation, ou saisissez le lieu à la main.',
            kind: AppToastKind.warning,
          );
        }
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      Placemark? place;
      try {
        final marks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (marks.isNotEmpty) place = marks.first;
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _applyPlace(place, overwrite: ask);
      });
      final city = _cityCtrl.text.trim();
      if (city.isNotEmpty) {
        _toast('Ville détectée', kind: AppToastKind.success);
      }
    } catch (_) {
      if (ask) {
        _toast(
          'Impossible de lire la position pour le moment.',
          kind: AppToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _applyPlace(Placemark? place, {required bool overwrite}) {
    if (place == null) return;
    _detectedPlace = place;
    if (overwrite || !_userChoseCountry) {
      final match = _countryFromPlace(place);
      if (match != null) _country = match;
    }
    final city = _cityFromPlace(place);
    if (city == null) return;
    if (overwrite || _cityCtrl.text.trim().isEmpty) _cityCtrl.text = city;
  }

  CountryModel? _countryFromPlace(Placemark place) {
    final iso = place.isoCountryCode?.trim().toLowerCase();
    if (iso != null && iso.isNotEmpty) {
      for (final country in _countries) {
        if (country.isoCode == iso) return country;
      }
    }
    final name = _fold(place.country ?? '');
    if (name.isEmpty) return null;
    for (final country in _countries) {
      if (_fold(country.name) == name) return country;
    }
    return null;
  }

  String? _cityFromPlace(Placemark place) {
    for (final value in [
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
    ]) {
      final city = value?.trim() ?? '';
      if (city.isNotEmpty) return city;
    }
    return null;
  }

  String _fold(String value) {
    const from = 'àáâãäåèéêëìíîïòóôõöùúûüýÿçñ';
    const to = 'aaaaaaeeeeiiiiooooouuuuyycn';
    final buffer = StringBuffer();
    for (final char in value.toLowerCase().split('')) {
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }

  Future<void> _pickLabel() async {
    final customCtrl = TextEditingController(
      text: _presets.any((p) => p.label == _labelCtrl.text.trim())
          ? ''
          : _labelCtrl.text.trim(),
    );
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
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
                  for (final preset in _presets)
                    ListTile(
                      leading: Icon(preset.icon, color: TravexColors.primaryDark),
                      title: Text(
                        preset.label,
                        style: TravexTypography.style(fontWeight: FontWeight.w700),
                      ),
                      trailing: _labelCtrl.text.trim() == preset.label
                          ? const Icon(Icons.check_rounded, color: TravexColors.primary)
                          : null,
                      onTap: () => Navigator.pop(ctx, preset.label),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: TextField(
                      controller: customCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(hintText: 'Autre libellé'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: FilledButton(
                      onPressed: () {
                        final value = customCtrl.text.trim();
                        if (value.isEmpty) return;
                        Navigator.pop(ctx, value);
                      },
                      child: const Text('Utiliser ce libellé'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => customCtrl.dispose());
    if (picked != null && picked.trim().isNotEmpty) {
      setState(() => _labelCtrl.text = picked.trim());
    }
  }

  void _toast(String message, {AppToastKind kind = AppToastKind.info}) {
    AppToast.show(context, message: message, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          bottom: false,
          child: _loadingCountries && _countries.isEmpty
              ? const FormShimmer()
              : Column(
            children: [
              LinearProgressIndicator(
                value: (_step + 1) / 3,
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
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _Step(
                      title: 'Où livrer ?',
                      subtitle: 'Le pays et la ville suffisent pour commencer.',
                      primaryLabel: 'Suivant',
                      enabled: _placeReady,
                      onPrimary: () => _goTo(1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ChoiceField(
                            label: 'Pays',
                            value: _loadingCountries && _country == null
                                ? null
                                : _country?.name,
                            placeholder: _loadingCountries
                                ? 'Chargement des pays…'
                                : 'Choisir un pays',
                            icon: Icons.keyboard_arrow_down_rounded,
                            onTap: _countries.isEmpty ? null : _pickCountry,
                          ),
                          if (_countryError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _countryError!,
                                style: TravexTypography.style(
                                  fontSize: 13,
                                  color: TravexColors.error,
                                ),
                              ),
                            ),
                          CitySuggestField(controller: _cityCtrl),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _locating ? null : () => _detectLocation(),
                              icon: _locating
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Icon(
                                      _latitude == null
                                          ? Icons.my_location_rounded
                                          : Icons.check_circle_rounded,
                                    ),
                              label: Text(
                                _locating
                                    ? 'Localisation…'
                                    : _latitude != null && _cityCtrl.text.trim().isNotEmpty
                                        ? 'Ville détectée'
                                        : 'Activer la localisation',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Step(
                      title: 'Précisez le lieu',
                      subtitle: 'Au moins la commune, le quartier ou l’avenue.',
                      primaryLabel: 'Suivant',
                      enabled: _detailReady,
                      onPrimary: () => _goTo(2),
                      child: Column(
                        children: [
                          TypingSuggestField(
                            controller: _communeCtrl,
                            hint: 'Commune',
                            caption: DrcCommunes.resolveCity(_cityCtrl.text),
                            options: DrcCommunes.forCity(_cityCtrl.text),
                          ),
                          _LineField(
                            controller: _quartierCtrl,
                            hint: 'Quartier',
                            textCapitalization: TextCapitalization.words,
                          ),
                          _LineField(
                            controller: _avenueCtrl,
                            hint: 'Avenue',
                            textCapitalization: TextCapitalization.words,
                          ),
                          _LineField(
                            controller: _numberCtrl,
                            hint: 'Numéro',
                          ),
                          _LineField(
                            controller: _landmarkCtrl,
                            hint: 'Point de repère',
                            textCapitalization: TextCapitalization.sentences,
                          ),
                        ],
                      ),
                    ),
                    _Step(
                      title: 'Comment la reconnaître ?',
                      subtitle: _lockedDefault && widget.isFirstAddress
                          ? 'Cette première adresse servira aux livraisons.'
                          : 'Un libellé clair, et un numéro sur place si besoin.',
                      primaryLabel: _editing ? 'Enregistrer' : 'Ajouter',
                      enabled: _phoneReady && !_saving,
                      loading: _saving,
                      onPrimary: _save,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ChoiceField(
                            label: 'Libellé',
                            value: _labelCtrl.text.trim().isEmpty
                                ? null
                                : _labelCtrl.text.trim(),
                            placeholder: 'Maison, bureau…',
                            icon: Icons.keyboard_arrow_down_rounded,
                            onTap: _pickLabel,
                          ),
                          _LineField(
                            controller: _phoneCtrl,
                            hint: 'Téléphone sur place',
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 18),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _lockedDefault || _isDefault,
                            onChanged: _lockedDefault
                                ? null
                                : (value) => setState(() => _isDefault = value),
                            title: Text(
                              'Adresse de livraison',
                              style: TravexTypography.style(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              _lockedDefault
                                  ? 'C’est l’adresse utilisée pour livrer vos commandes.'
                                  : 'Les prochaines commandes partiront vers cette adresse.',
                              style: TravexTypography.style(
                                fontSize: 13,
                                color: TravexColors.textMuted,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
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

class _PlaceKind {
  final String label;
  final IconData icon;

  const _PlaceKind(this.label, this.icon);
}

class _Step extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;

  const _Step({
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

class _LineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  const _LineField({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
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

class _ChoiceField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final IconData icon;
  final VoidCallback? onTap;

  const _ChoiceField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final filled = value != null && value!.trim().isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: TravexColors.border, width: 1.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TravexTypography.style(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TravexColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    filled ? value! : placeholder,
                    style: TravexTypography.style(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: filled ? TravexColors.textMain : const Color(0xFFB0B6C0),
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, color: TravexColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CountrySheet extends StatefulWidget {
  final List<CountryModel> countries;
  final CountryModel? selected;

  const _CountrySheet({required this.countries, required this.selected});

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final visible = widget.countries.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) || (c.phoneCode ?? '').contains(query);
    }).toList();

    final height = MediaQuery.sizeOf(context).height * 0.62;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: height,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TravexColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un pays',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final country = visible[index];
                    final selected = country.id == widget.selected?.id;
                    return ListTile(
                      title: Text(country.name),
                      subtitle: country.phoneCode == null ? null : Text(country.phoneCode!),
                      trailing: selected
                          ? const Icon(Icons.check_rounded, color: TravexColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, country),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
    );
  }
}
