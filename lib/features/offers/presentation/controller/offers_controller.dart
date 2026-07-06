import 'package:sylvia_bond_provider/features/offers/data/enum/offer_filter.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersController extends GetxController implements GetxService {
  static OffersController get find => Get.find<OffersController>();

  final OffersService offersService;

  OffersController({required this.offersService});

  List<OfferModel> _offers = const <OfferModel>[];
  List<OfferModel> get offers => _offers;

  OfferFilter _selectedFilter = OfferFilter.all;
  OfferFilter get selectedFilter => _selectedFilter;

  OfferModel? _selectedOffer;
  OfferModel? get selectedOffer => _selectedOffer;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  List<OfferModel> get activeOffers => offersForStatus(OfferStatus.active);

  List<OfferModel> get scheduledOffers => offersForStatus(OfferStatus.scheduled);

  List<OfferModel> get filteredOffers {
    final OfferStatus? status = _selectedFilter.status;
    if (status == null) return _offers;
    return offersForStatus(status);
  }

  bool get hasVisibleOffers => filteredOffers.isNotEmpty;

  List<OfferModel> offersForStatus(OfferStatus status) =>
      _offers.where((OfferModel offer) => offer.status == status).toList(growable: false);

  List<OfferModel> filteredOffersForStatus(OfferStatus status) =>
      filteredOffers.where((OfferModel offer) => offer.status == status).toList(growable: false);

  @override
  void onInit() {
    super.onInit();
    loadOffers();
  }

  Future<void> loadOffers() async {
    _isLoading = true;
    update();
    try {
      final OfferListModel offers = await offersService.getOffers();
      _offers = offers.items;
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  void selectFilter(OfferFilter filter) {
    if (_selectedFilter == filter) return;

    _selectedFilter = filter;
    update();
  }

  Future<OfferModel?> loadOfferDetails(String id) async {
    _selectedOffer = await offersService.getOfferDetails(id);
    update();
    return _selectedOffer;
  }

  Future<OfferModel?> createOffer({required OfferRequestModel request}) async {
    final OfferModel? createdOffer = await offersService.createOffer(request: request);
    if (createdOffer == null) return null;

    _offers = <OfferModel>[..._offers, createdOffer];
    update();
    return createdOffer;
  }

  Future<OfferModel?> updateOffer({required String id, required OfferRequestModel request}) async {
    final OfferModel? updatedOffer = await offersService.updateOffer(id: id, request: request);
    if (updatedOffer == null) return null;

    _offers = _offers
        .map((OfferModel offer) => offer.id == id ? updatedOffer : offer)
        .toList(growable: false);
    if (_selectedOffer?.id == id) _selectedOffer = updatedOffer;
    update();
    return updatedOffer;
  }

  Future<bool> deleteOffer(String id) async {
    final bool deleted = await offersService.deleteOffer(id);
    if (!deleted) return false;

    _offers = _offers.where((OfferModel offer) => offer.id != id).toList(growable: false);
    if (_selectedOffer?.id == id) _selectedOffer = null;
    update();
    return true;
  }
}
