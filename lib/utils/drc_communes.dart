/// Communes des principales villes de la RDC, pour la saisie d'adresse.
class DrcCommunes {
  static const Map<String, List<String>> byCity = {
    'Kinshasa': [
      'Bandalungwa',
      'Kalamu',
      'Kasa-Vubu',
      'Kintambo',
      'Lingwala',
      'Ngaliema',
      'Gombe',
      'Barumbu',
      'Kinshasa',
      'Lemba',
      'Limete',
      'Matete',
      'Ngiri-Ngiri',
      'Bumbu',
      'Makala',
      'Mont-Ngafula',
      'Selembao',
      'Ngaba',
      'Kisenso',
      'Ndjili',
      'Kimbanseke',
      'Masina',
      'Nsele',
      'Maluku',
    ],
    'Lubumbashi': [
      'Lubumbashi',
      'Kamalondo',
      'Kampemba',
      'Katuba',
      'Kenya',
      'Ruashi',
      'Annexe',
    ],
    'Mbuji-Mayi': [
      'Bipemba',
      'Dibindi',
      'Diulu',
      'Kanshi',
      'Muya',
    ],
    'Kisangani': [
      'Makiso',
      'Kabondo',
      'Kisangani',
      'Lubunga',
      'Mangobo',
      'Tshopo',
    ],
    'Goma': [
      'Goma',
      'Karisimbi',
    ],
    'Bukavu': [
      'Bagira',
      'Ibanda',
      'Kadutu',
    ],
    'Kananga': [
      'Kananga',
      'Katoka',
      'Lukonga',
      'Nganza',
      'Ndesha',
    ],
    'Matadi': [
      'Mvuzi',
      'Nzanza',
      'Matadi',
    ],
  };

  /// Communes de la ville saisie, ou toute la liste si la ville n'est pas reconnue.
  static List<String> forCity(String? city) {
    final key = resolveCity(city);
    if (key != null) return byCity[key]!;
    final all = <String>[];
    final seen = <String>{};
    for (final communes in byCity.values) {
      for (final name in communes) {
        if (seen.add(loose(name))) all.add(name);
      }
    }
    return all;
  }

  static String? resolveCity(String? city) {
    final key = loose(city ?? '');
    if (key.isEmpty) return null;
    for (final name in byCity.keys) {
      if (loose(name) == key) return name;
    }
    return null;
  }

  static String loose(String value) {
    const from = 'àáâãäåèéêëìíîïòóôõöùúûüýÿçñ';
    const to = 'aaaaaaeeeeiiiiooooouuuuyycn';
    final buffer = StringBuffer();
    for (final char in value.toLowerCase().split('')) {
      if (char == ' ' || char == '-' || char == '_' || char == "'") continue;
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }
}
