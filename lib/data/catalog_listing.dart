import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/models/product_model.dart';

/// Transforme une publication API en annonce affichée dans le Market et le fil.
TravexListing listingFromProduct(ProductModel product) {
  final images = product.media
      .map((media) => ProfileCtrl.mediaUrl(media.filePath))
      .whereType<String>()
      .toList();
  final city = _cityOf(product);
  final place = [
    city.isEmpty ? product.originCity : city,
    product.originCountry,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
  final published = product.publishedAt;
  final fresh = published != null &&
      DateTime.now().difference(published).inDays < 7;

  return TravexListing(
    id: '${product.id}',
    title: product.title,
    description: product.description ?? '',
    price: product.price,
    currency: product.currency?.symbol ?? product.currency?.name ?? '',
    imageUrls: images,
    category: product.category?.name ?? '',
    location: place.isEmpty ? (product.shop?.name ?? 'Boutique') : place,
    city: city,
    sellerName: product.shop?.name ??
        product.sellerProfile?.displayName ??
        'Boutique',
    sellerAvatar: ProfileCtrl.mediaUrl(product.shop?.logo),
    sellerVerified: true,
    isNew: fresh,
    shipsInternational: (product.originCountry ?? '').trim().isNotEmpty,
    variantCount: product.variants.where((item) => item.isActive).length,
  );
}

String _cityOf(ProductModel product) {
  final origin = product.originCity?.trim() ?? '';
  if (origin.isNotEmpty) return origin;
  return cityFromAddress(product.shop?.address);
}

/// Ville lue dans l'adresse de la boutique, par exemple Kinshasa.
String cityFromAddress(String? address) {
  final value = address?.trim() ?? '';
  if (value.isEmpty) return '';
  final parts = value
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  const countries = ['congo', 'rdc', 'rd congo'];
  if (parts.length >= 2 &&
      countries.any((country) => parts.last.toLowerCase().contains(country))) {
    return parts[parts.length - 2];
  }
  const cities = [
    'kinshasa',
    'lubumbashi',
    'goma',
    'bukavu',
    'kisangani',
    'matadi',
    'mbuji-mayi',
    'kananga',
  ];
  for (final part in parts.reversed) {
    if (cities.contains(part.toLowerCase())) return part;
  }
  return parts.length == 1 ? parts.first : '';
}

List<TravexListing> similarCatalogListings(
  TravexListing listing,
  List<TravexListing> source,
) {
  final same = source
      .where((item) => item.id != listing.id && item.category == listing.category)
      .toList();
  if (same.length >= 4) return same.take(6).toList();
  final others = source.where((item) => item.id != listing.id && !same.contains(item));
  return [...same, ...others].take(6).toList();
}
