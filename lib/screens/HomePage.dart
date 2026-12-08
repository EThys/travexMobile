import 'package:flutter/material.dart';
import 'package:travex/utils/Constantes.dart';
import 'package:travex/utils/Routes.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Constantes.appName),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(Routes.searchRoute),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(Routes.cartRoute),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Marketplace',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            Constantes.appTagline,
            style: TextStyle(color: Colors.grey.shade700, height: 1.4),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: const Text('Catalogue bientôt prêt'),
              subtitle: const Text('Structure Travex initialisée'),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
