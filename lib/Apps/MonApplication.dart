import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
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

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: Constantes.appName,
      themeMode: ThemeMode.light,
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
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B1F33),
          brightness: Brightness.light,
        ),
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      initialRoute: initialRoute,
      onGenerateRoute: RoutesManager.route,
    );
  }
}
