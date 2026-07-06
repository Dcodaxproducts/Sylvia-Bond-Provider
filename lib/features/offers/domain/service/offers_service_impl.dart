import 'dart:convert';

import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import '../../data/model/models.dart';
import '../../data/repository/offers_repo.dart';
import 'offers_service.dart';

class OffersServiceImpl implements OffersService {
  final OffersRepo offersRepo;

  const OffersServiceImpl({required this.offersRepo});

  @override
  Future<OfferListModel> getOffers({OfferQueryModel query = const OfferQueryModel()}) async {
    final ApiResult<Response> result = await offersRepo.getOffers(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json != null) return OfferListModel.fromEnvelope(json);
    }
    return OfferListModel.empty();
  }

  @override
  Future<OfferModel?> getOfferDetails(String id) async {
    final ApiResult<Response> result = await offersRepo.getOffer(id);
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic> && data.isNotEmpty) return OfferModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<OfferModel?> createOffer({required OfferRequestModel request}) async {
    final ApiResult<Response> result = await offersRepo.createOffer(request.toJson());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic> && data.isNotEmpty) return OfferModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<OfferModel?> updateOffer({required String id, required OfferRequestModel request}) async {
    final ApiResult<Response> result = await offersRepo.updateOffer(id, request.toJson());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic> && data.isNotEmpty) return OfferModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<bool> deleteOffer(String id) async {
    final ApiResult<Response> result = await offersRepo.deleteOffer(id);
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      return json?['success'] != false;
    }
    return false;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
