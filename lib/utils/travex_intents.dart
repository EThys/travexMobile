class TravexIntentOption {
  final String id;
  final String title;
  final String subtitle;
  final String icon;

  const TravexIntentOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class TravexInterest {
  final String id;
  final String label;
  final String emoji;

  const TravexInterest({
    required this.id,
    required this.label,
    required this.emoji,
  });
}

const travexIntents = <TravexIntentOption>[
  TravexIntentOption(
    id: 'buy',
    title: 'Acheter',
    subtitle: 'Trouver des produits locaux et internationaux',
    icon: '🛍️',
  ),
  TravexIntentOption(
    id: 'sell',
    title: 'Vendre',
    subtitle: 'Mettre en ligne boutique, colis ou stock',
    icon: '📦',
  ),
  TravexIntentOption(
    id: 'both',
    title: 'Les deux',
    subtitle: 'Acheter et vendre sur la même plateforme',
    icon: '🔄',
  ),
  TravexIntentOption(
    id: 'explore',
    title: 'Explorer',
    subtitle: 'Découvrir sans engagement pour l’instant',
    icon: '✨',
  ),
];

const travexInterests = <TravexInterest>[
  TravexInterest(id: 'fashion', label: 'Mode', emoji: '👗'),
  TravexInterest(id: 'beauty', label: 'Beauté', emoji: '💄'),
  TravexInterest(id: 'electronics', label: 'Électronique', emoji: '📱'),
  TravexInterest(id: 'home', label: 'Maison', emoji: '🏠'),
  TravexInterest(id: 'auto', label: 'Auto & moto', emoji: '🚗'),
  TravexInterest(id: 'food', label: 'Alimentation', emoji: '🥗'),
  TravexInterest(id: 'kids', label: 'Enfants', emoji: '🧸'),
  TravexInterest(id: 'sport', label: 'Sport', emoji: '⚽'),
  TravexInterest(id: 'craft', label: 'Artisanat', emoji: '🧵'),
  TravexInterest(id: 'services', label: 'Services', emoji: '🛠️'),
  TravexInterest(id: 'travel', label: 'Voyage', emoji: '✈️'),
  TravexInterest(id: 'appliances', label: 'Électroménager', emoji: '🧊'),
  TravexInterest(id: 'jewelry', label: 'Bijoux', emoji: '💎'),
  TravexInterest(id: 'books', label: 'Livres', emoji: '📚'),
  TravexInterest(id: 'health', label: 'Santé', emoji: '💊'),
  TravexInterest(id: 'agro', label: 'Agro', emoji: '🌾'),
];
