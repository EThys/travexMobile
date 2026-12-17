import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/utils/StockageKeys.dart';

class TravexThemeController extends ChangeNotifier {
  TravexThemeController._() {
    final raw = GetStorage().read(StockageKeys.themeModeKey);
    _mode = switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  static final instance = TravexThemeController._();

  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  bool isDark(BuildContext context) {
    if (_mode == ThemeMode.dark) return true;
    if (_mode == ThemeMode.light) return false;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;
    await GetStorage().write(
      StockageKeys.themeModeKey,
      value ? 'dark' : 'light',
    );
    notifyListeners();
  }
}
