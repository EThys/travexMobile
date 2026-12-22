import 'package:share_plus/share_plus.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Ouvre le partage système d'une publication.
Future<void> shareListing(TravexListing listing) {
  final price = formatTravexMoney(listing.price, currency: listing.currency);
  final city = listing.displayCity;
  final lines = <String>[
    listing.displayTitle,
    price,
    if (city.isNotEmpty) 'Ville : $city',
    'Disponible sur Travex',
  ];
  return SharePlus.instance.share(
    ShareParams(
      text: lines.join('\n'),
      subject: listing.displayTitle,
    ),
  );
}
