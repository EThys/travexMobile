import 'package:flutter/material.dart';
import 'package:travex/screens/BottomNavBar.dart';
import 'package:travex/screens/HomePage.dart';
import 'package:travex/screens/OnboardingPage.dart';
import 'package:travex/screens/SplashScreen.dart';
import 'package:travex/screens/auth/LoginScreen.dart';
import 'package:travex/screens/auth/RegisterScreen.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/login_route_args.dart';

class RoutesManager {
  static Route route(RouteSettings r) {
    switch (r.name) {
      case Routes.splashRoute:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case Routes.onboardingRoute:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case Routes.loginRoute:
        final loginArgs = r.arguments;
        if (loginArgs is LoginRouteArgs) {
          return MaterialPageRoute(
            builder: (_) => LoginScreen(
              prefillContact: loginArgs.contact,
              prefillCountryCode: loginArgs.countryCode,
              prefillIsPhone: loginArgs.isPhone,
            ),
          );
        }
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case Routes.registerRoute:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case Routes.homeRoute:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case Routes.bottomPageRoute:
        return MaterialPageRoute(builder: (_) => const BottomNavBar());
      case Routes.searchRoute:
      case Routes.cartRoute:
      case Routes.favoritesRoute:
      case Routes.profileRoute:
      case Routes.createListingRoute:
      case Routes.productDetailRoute:
      case Routes.helpSupportRoute:
      case Routes.notificationPageRoute:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(r.name ?? 'Travex')),
            body: Center(child: Text('Route ${r.name} — à brancher')),
          ),
        );
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
