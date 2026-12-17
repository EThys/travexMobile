import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/theme/travex_theme.dart';
import 'package:travex/theme/travex_theme_controller.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/RoutesManager.dart';
import 'package:travex/utils/StockageKeys.dart';

class MonApplication extends StatelessWidget {
  MonApplication({super.key});

  final GetStorage _stockage = GetStorage();
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final isFirstLaunch = _stockage.read(StockageKeys.firstLaunchKey) ?? true;
    final token = _stockage.read(StockageKeys.tokenKey);

    String initialRoute = Routes.splashRoute;
    if (isFirstLaunch == true) {
      initialRoute = Routes.splashRoute;
    } else if (token != null && token.toString().trim().isNotEmpty) {
      initialRoute = Routes.bottomPageRoute;
    }

    return ToastificationWrapper(
      child: ListenableBuilder(
      listenable: TravexThemeController.instance,
      builder: (context, _) => MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: Constantes.appName,
      themeMode: TravexThemeController.instance.mode,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTravexTheme(),
      darkTheme: buildTravexTheme(dark: true),
      initialRoute: initialRoute,
      onGenerateRoute: RoutesManager.route,
    ),
    ),
    );
  }
}
