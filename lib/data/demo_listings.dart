import 'package:travex/models/listing.dart';

/// Catalogue démo pour le feed Discover + détails.
const demoListings = <TravexListing>[
  TravexListing(
    id: 'tx-001',
    title: 'iPhone 14 Pro — 256 Go Deep Purple',
    description:
        'État impeccable, batterie 94 %, boîte complète. Livraison Kinshasa & international. Garantie vendeur 7 jours.',
    price: 720,
    compareAtPrice: 890,
    imageUrls: [
      'https://images.unsplash.com/photo-1678652197831-2d180705cd2c?w=900',
      'https://images.unsplash.com/photo-1678911820864-e2c555c82e84?w=900',
    ],
    rating: 4.8,
    reviewCount: 126,
    category: 'Électronique',
    location: 'Gombe, Kinshasa',
    sellerName: 'Tech Hub RDC',
    sellerVerified: true,
    sellerSales: 842,
    tags: ['promo', 'express'],
    shipsInternational: true,
  ),
  TravexListing(
    id: 'tx-002',
    title: 'Robe wax premium — édition Kin',
    description:
        'Tissu wax authentique, coupe moderne. Tailles S à XL. Expédition RDC, Afrique & Europe.',
    price: 45,
    compareAtPrice: 68,
    imageUrls: [
      'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=900',
      'https://images.unsplash.com/photo-1515372039744-b8f0229efdcb?w=900',
    ],
    rating: 4.6,
    reviewCount: 89,
    category: 'Mode',
    location: 'Limete, Kinshasa',
    sellerName: 'Maison Nuru',
    sellerVerified: true,
    sellerSales: 310,
    tags: ['fait main'],
    isNew: true,
  ),
  TravexListing(
    id: 'tx-003',
    title: 'Sneakers Air Max — White / Teal',
    description:
        'Neuves, pointure 42–45. Authentiques. Paiement sécurisé Travex + retrait agence.',
    price: 110,
    compareAtPrice: 145,
    imageUrls: [
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=900',
      'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=900',
    ],
    rating: 4.7,
    reviewCount: 204,
    category: 'Mode',
    location: 'Ngaliema, Kinshasa',
    sellerName: 'Street Luxe',
    sellerVerified: true,
    sellerSales: 1204,
    tags: ['bestseller'],
  ),
  TravexListing(
    id: 'tx-004',
    title: 'MacBook Air M2 — 8/256 Silver',
    description:
        'Peu servi, clavier AZERTY, chargeur d’origine. Idéal études & business.',
    price: 980,
    compareAtPrice: 1190,
    imageUrls: [
      'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900',
      'https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=900',
    ],
    rating: 4.9,
    reviewCount: 67,
    category: 'Électronique',
    location: 'Bruxelles ↔ Kinshasa',
    sellerName: 'EuroLink Store',
    sellerVerified: true,
    sellerSales: 455,
    tags: ['international'],
    shipsInternational: true,
  ),
  TravexListing(
    id: 'tx-005',
    title: 'Canapé modular Scandinave 3 places',
    description:
        'Tissu anti-tache, structure bois massif. Livraison à domicile Kinshasa.',
    price: 320,
    compareAtPrice: 410,
    imageUrls: [
      'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=900',
      'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?w=900',
    ],
    rating: 4.4,
    reviewCount: 41,
    category: 'Maison',
    location: 'Kinshasa',
    sellerName: 'Home & Co',
    sellerVerified: false,
    sellerSales: 98,
    tags: ['maison'],
  ),
  TravexListing(
    id: 'tx-006',
    title: 'Parfum Oud Royal 100 ml',
    description:
        'Fragrance longue tenue, flacon scellé. Expédition express Afrique centrale.',
    price: 58,
    compareAtPrice: 79,
    imageUrls: [
      'https://images.unsplash.com/photo-1541643600914-78b084683601?w=900',
      'https://images.unsplash.com/photo-1594035910387-fea47794261f?w=900',
    ],
    rating: 4.5,
    reviewCount: 152,
    category: 'Beauté',
    location: 'Dubai → Kinshasa',
    sellerName: 'Orient Beauty',
    sellerVerified: true,
    sellerSales: 2200,
    tags: ['beauté', 'import'],
    isNew: true,
  ),
  TravexListing(
    id: 'tx-007',
    title: 'Vélo électrique urbain 25 km/h',
    description:
        'Batterie 36V, autonomie 45 km. Parfait pour Kinshasa. SAV inclus 3 mois.',
    price: 540,
    compareAtPrice: 650,
    imageUrls: [
      'https://images.unsplash.com/photo-1571068316344-75bc76f77890?w=900',
      'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=900',
    ],
    rating: 4.3,
    reviewCount: 33,
    category: 'Sport',
    location: 'Kintambo',
    sellerName: 'Move Africa',
    sellerVerified: true,
    sellerSales: 76,
    tags: ['mobilité'],
  ),
  TravexListing(
    id: 'tx-008',
    title: 'Sac cuir artisanal — édition limitée',
    description:
        'Cuir pleine fleur, couture main. Une pièce unique signée atelier local.',
    price: 95,
    imageUrls: [
      'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=900',
      'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=900',
    ],
    rating: 4.8,
    reviewCount: 58,
    category: 'Mode',
    location: 'Matadi / Kinshasa',
    sellerName: 'Atelier Kongo',
    sellerVerified: true,
    sellerSales: 190,
    tags: ['artisanat'],
    isNew: true,
  ),
];

const homeCategoryGroups = <String, String>{
  'men': 'Mode',
  'women': 'Mode',
  'shoes': 'Mode',
  'phones': 'Électronique',
  'computers': 'Électronique',
  'home': 'Maison',
  'beauty': 'Beauté',
  'sport': 'Sport',
  'auto': 'Auto',
};

List<TravexListing> listingsForHomeCategory(String categoryId) {
  if (categoryId == 'all') return List<TravexListing>.of(demoListings);
  return demoListings
      .where((item) => _matchesHomeCategory(item, categoryId))
      .toList();
}

bool _matchesHomeCategory(TravexListing item, String categoryId) {
  final title = item.title.toLowerCase();
  switch (categoryId) {
    case 'shoes':
      return title.contains('sneaker') || title.contains('chauss');
    case 'phones':
      return title.contains('iphone') ||
          title.contains('phone') ||
          title.contains('téléphone');
    case 'computers':
      return title.contains('macbook') || title.contains('ordinateur');
    case 'men':
      return item.category == 'Mode' && !title.contains('robe');
    case 'women':
      return item.category == 'Mode' &&
          (title.contains('robe') || title.contains('sac'));
    default:
      final group = homeCategoryGroups[categoryId];
      return group != null && item.category == group;
  }
}

List<TravexListing> similarListingsFor(TravexListing listing) {
  final sameCategory = demoListings
      .where((e) => e.id != listing.id && e.category == listing.category)
      .toList();
  if (sameCategory.length >= 4) return sameCategory.take(6).toList();

  final others = demoListings.where((e) => e.id != listing.id).toList();
  return [...sameCategory, ...others.where((e) => !sameCategory.contains(e))]
      .take(6)
      .toList();
}
