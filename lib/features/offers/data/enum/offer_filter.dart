import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';

enum OfferFilter {
  all('all', null),
  active('active', OfferStatus.active),
  pending('pending', OfferStatus.pending),
  scheduled('scheduled', OfferStatus.scheduled),
  inactive('inactive', OfferStatus.inactive),
  expired('expired', OfferStatus.expired),
  rejected('rejected', OfferStatus.rejected);

  const OfferFilter(this.labelKey, this.status);

  final String labelKey;
  final OfferStatus? status;
}
