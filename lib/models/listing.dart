class TravexListing {
  final String id;
  final String title;
  final String description;
  final num price;
  final num? compareAtPrice;
  final String currency;
  final List<String> imageUrls;
  final double rating;
  final int reviewCount;
  final String category;
  final String location;
  final String city;
  final String sellerName;
  final String? sellerAvatar;
  final bool sellerVerified;
  final int sellerSales;
  final List<String> tags;
  final bool isNew;
  final bool shipsInternational;
  final int variantCount;

  const TravexListing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.compareAtPrice,
    this.currency = 'USD',
    required this.imageUrls,
    this.rating = 4.5,
    this.reviewCount = 0,
    required this.category,
    required this.location,
    this.city = '',
    required this.sellerName,
    this.sellerAvatar,
    this.sellerVerified = false,
    this.sellerSales = 0,
    this.tags = const [],
    this.isNew = false,
    this.shipsInternational = true,
    this.variantCount = 0,
  });

  String get heroTag => 'listing-$id';

  /// Titre affiché sans tiret séparateur : « iPhone 14 Pro 256 Go ».
  String get displayTitle => displayListingTitle(title);

  String? get coverUrl => imageUrls.isEmpty ? null : imageUrls.first;

  /// Ville où se trouve le bien.
  String get displayCity {
    final named = city.trim();
    if (named.isNotEmpty) return named;
    final place = location.trim();
    if (place.isEmpty || place == sellerName.trim()) return '';
    return place.split(',').last.trim();
  }

  /// Annonce proposée depuis l'extérieur de la RDC.
  bool get isOutsideCongo {
    final place = location.toLowerCase();
    const abroad = [
      'bruxelles',
      'dubai',
      'paris',
      'lagos',
      'nairobi',
      'johannesburg',
      'abidjan',
      'london',
      'lisbonne',
    ];
    if (abroad.any(place.contains)) return true;
    return place.contains('↔') || place.contains('→') || place.contains('->');
  }
}

/// Retire les tirets utilisés comme séparateur, pas ceux collés à un mot.
String displayListingTitle(String title) {
  return title
      .replaceAll(RegExp(r'\s+[—–\-]\s+'), ' ')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();
}

class ProductDetailArgs {
  final TravexListing listing;
  final List<TravexListing>? similar;

  const ProductDetailArgs({
    required this.listing,
    this.similar,
  });
}
