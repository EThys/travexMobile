import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/controllers/AddressCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/CatalogCtrl.dart';
import 'package:travex/controllers/ProductCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _rise;
  late final Animation<double> _line;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.45, curve: Curves.easeOutCubic),
    );
    _rise = Tween<double>(begin: 12, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.45, curve: Curves.easeOutCubic),
      ),
    );
    _line = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

    _controller.forward();
    _boot();
  }

  Future<void> _boot() async {
    unawaited(AddressCtrl().countries(refresh: true));
    final token = GetStorage().read(StockageKeys.tokenKey)?.toString().trim();
    if (token != null && token.isNotEmpty) {
      unawaited(ProfileCtrl().show(refresh: true));
      unawaited(AddressCtrl().list(refresh: true));
      unawaited(SellerProfileCtrl().show(refresh: true));
      unawaited(ShopCtrl().list(refresh: true));
      unawaited(ProductCtrl().list(refresh: true));
      unawaited(CatalogCtrl().categories(refresh: true));
      unawaited(CatalogCtrl().currencies(refresh: true));
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    final storage = GetStorage();
    await storage.write(StockageKeys.firstLaunchKey, false);
    await storage.write(StockageKeys.onboardingDoneKey, true);
    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: TravexColors.white,
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fade.value,
                  child: Transform.translate(
                    offset: Offset(0, _rise.value),
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: TravexColors.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      'T',
                      style: TravexTypography.style(
                        color: TravexColors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    Constantes.appName,
                    style: TravexTypography.style(
                      color: TravexColors.primaryDark,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 28 + bottom,
            child: Center(
              child: SizedBox(
                width: 72,
                height: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: ColoredBox(
                    color: const Color(0xFFE7E9EE),
                    child: AnimatedBuilder(
                      animation: _line,
                      builder: (context, _) {
                        return FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _line.value.clamp(0.04, 1),
                          child: const ColoredBox(color: TravexColors.primary),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
