import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final storage = GetStorage();
    final isFirstLaunch = storage.read(StockageKeys.firstLaunchKey) ?? true;
    final token = storage.read(StockageKeys.tokenKey);

    if (isFirstLaunch == true) {
      Navigator.of(context).pushReplacementNamed(Routes.onboardingRoute);
      return;
    }

    if (token != null && token.toString().trim().isNotEmpty) {
      Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
      return;
    }

    Navigator.of(context).pushReplacementNamed(Routes.homeRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F33),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Constantes.appName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                Constantes.appTagline,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Color(0xFF38BDF8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
