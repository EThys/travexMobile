import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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

/// Icône marketplace selon le nom de catégorie.
IconData iconForCategoryName(String name) {
  final key = name
      .toLowerCase()
      .replaceAll('é', 'e')
      .replaceAll('è', 'e')
      .replaceAll('ê', 'e')
      .trim();
  if (key.contains('aliment') || key.contains('food')) {
    return FontAwesomeIcons.utensils;
  }
  if (key.contains('mode') || key.contains('vetement') || key.contains('habit')) {
    return FontAwesomeIcons.shirt;
  }
  if (key.contains('electron')) return FontAwesomeIcons.plug;
  if (key.contains('maison') || key.contains('meuble')) {
    return FontAwesomeIcons.couch;
  }
  if (key.contains('beaut')) return FontAwesomeIcons.spa;
  if (key.contains('sport')) return FontAwesomeIcons.dumbbell;
  if (key.contains('enfant') || key.contains('bebe')) {
    return FontAwesomeIcons.baby;
  }
  if (key.contains('chaussure')) return FontAwesomeIcons.shoePrints;
  if (key.contains('telephone') || key.contains('phone')) {
    return FontAwesomeIcons.mobileScreen;
  }
  if (key.contains('ordinateur') || key.contains('laptop')) {
    return FontAwesomeIcons.laptop;
  }
  if (key.contains('auto') || key.contains('voiture')) {
    return FontAwesomeIcons.car;
  }
  if (key.contains('homme')) return FontAwesomeIcons.person;
  if (key.contains('femme')) return FontAwesomeIcons.personDress;
  if (key == 'tout' || key == 'all') return FontAwesomeIcons.grip;
  return FontAwesomeIcons.bagShopping;
}

const homeCategories = <HomeCategory>[
  HomeCategory(id: 'all', label: 'Tout', icon: FontAwesomeIcons.grip),
  HomeCategory(id: 'men', label: 'Homme', icon: FontAwesomeIcons.person),
  HomeCategory(id: 'women', label: 'Femme', icon: FontAwesomeIcons.personDress),
  HomeCategory(id: 'shoes', label: 'Chaussures', icon: FontAwesomeIcons.shoePrints),
  HomeCategory(id: 'phones', label: 'Téléphones', icon: FontAwesomeIcons.mobileScreen),
  HomeCategory(id: 'computers', label: 'Ordinateurs', icon: FontAwesomeIcons.laptop),
  HomeCategory(id: 'home', label: 'Maison', icon: FontAwesomeIcons.couch),
  HomeCategory(id: 'beauty', label: 'Beauté', icon: FontAwesomeIcons.spa),
  HomeCategory(id: 'sport', label: 'Sport', icon: FontAwesomeIcons.dumbbell),
  HomeCategory(id: 'auto', label: 'Auto', icon: FontAwesomeIcons.car),
];
