import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/StockageKeys.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text(
                'Achetez et vendez\npartout depuis Kinshasa',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Travex relie vendeurs et acheteurs en RDC et au-delà des frontières.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: Colors.grey.shade700,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () async {
                    await GetStorage().write(StockageKeys.firstLaunchKey, false);
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacementNamed(Routes.homeRoute);
                  },
                  child: const Text('Commencer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
