import '../../data/model/models.dart';

abstract class OffersService {
  Future<OfferListModel> getOffers({OfferQueryModel query = const OfferQueryModel()});

  Future<OfferModel?> getOfferDetails(String id);

  Future<OfferModel?> createOffer({required OfferRequestModel request});

  Future<OfferModel?> updateOffer({required String id, required OfferRequestModel request});

  Future<bool> deleteOffer(String id);
}
