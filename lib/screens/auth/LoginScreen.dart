import 'package:flutter/material.dart';
import 'package:travex/utils/Routes.dart';

class LoginScreen extends StatelessWidget {
  final String? prefillContact;
  final String? prefillCountryCode;
  final bool? prefillIsPhone;

  const LoginScreen({
    super.key,
    this.prefillContact,
    this.prefillCountryCode,
    this.prefillIsPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenue sur Travex',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connectez-vous pour acheter et vendre en RDC et à l’international.',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(Routes.bottomPageRoute);
                },
                child: const Text('Continuer (placeholder)'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pushNamed(Routes.registerRoute),
                child: const Text('Créer un compte'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
