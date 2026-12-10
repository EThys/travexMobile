import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class HomeCategory {
  final String id;
  final String label;
  final IconData icon;

  const HomeCategory({
    required this.id,
    required this.label,
    required this.icon,
  });
}

const homeCategories = <HomeCategory>[
  HomeCategory(id: 'all', label: 'Tout', icon: Iconsax.category),
  HomeCategory(id: 'men', label: 'Homme', icon: Iconsax.man),
  HomeCategory(id: 'women', label: 'Femme', icon: Iconsax.woman),
  HomeCategory(id: 'shoes', label: 'Chaussures', icon: Iconsax.bag_2),
  HomeCategory(id: 'phones', label: 'Téléphones', icon: Iconsax.mobile),
  HomeCategory(id: 'computers', label: 'Ordinateurs', icon: Iconsax.cpu),
  HomeCategory(id: 'home', label: 'Maison', icon: Iconsax.house),
  HomeCategory(id: 'beauty', label: 'Beauté', icon: Iconsax.brush_2),
  HomeCategory(id: 'sport', label: 'Sport', icon: Iconsax.weight),
  HomeCategory(id: 'auto', label: 'Auto', icon: Iconsax.car),
];
