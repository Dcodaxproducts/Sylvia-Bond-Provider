import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_discount_type.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/data/repository/offers_repo.dart';
import 'package:sylvia_bond_provider/features/offers/data/repository/offers_repo_impl.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service_impl.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('offers API integration', () {
    test('repo calls provider offers endpoints with primitive maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final OffersRepo repo = OffersRepoImpl(apiClient: apiClient);

      await repo.getOffers(<String, String>{'limit': '20', 'status': 'ACTIVE'});
      await repo.getOffer('offer-1');
      await repo.createOffer(<String, dynamic>{'title': 'Weekend Discount'});
      await repo.updateOffer('offer-1', <String, dynamic>{'status': 'INACTIVE'});
      await repo.deleteOffer('offer-1');

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerOffers, <String, String>{'limit': '20', 'status': 'ACTIVE'}),
        const _GetRequest('${Endpoints.providerOffers}/offer-1', null),
      ]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.providerOffers, <String, dynamic>{'title': 'Weekend Discount'}),
      ]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerOffers}/offer-1', <String, dynamic>{'status': 'INACTIVE'}),
      ]);
      expect(apiClient.deleteRequests, <String>['${Endpoints.providerOffers}/offer-1']);
    });

    test('service parses list/detail/create/update/delete envelopes', () async {
      final _StubOffersRepo repo = _StubOffersRepo(
        offersResult: Success<Response>(Response(_offerListEnvelope(), 200)),
        detailResult: Success<Response>(Response(_offerEnvelope(status: 'ACTIVE'), 200)),
        createResult: Success<Response>(Response(_offerEnvelope(status: 'SCHEDULED'), 201)),
        updateResult: Success<Response>(Response(_offerEnvelope(status: 'INACTIVE'), 200)),
        deleteResult: Success<Response>(Response('{"success":true}', 200)),
      );
      final OffersService service = OffersServiceImpl(offersRepo: repo);

      final OfferListModel offers = await service.getOffers(
        query: const OfferQueryModel(limit: 20, status: 'ACTIVE'),
      );
      final OfferModel? detail = await service.getOfferDetails('offer-1');
      final OfferModel? created = await service.createOffer(
        request: const OfferRequestModel(
          itemId: 'gift-1',
          title: 'Weekend Discount',
          discountType: OfferDiscountType.percentage,
          discountValue: 20,
          startDate: '2026-06-01T00:00:00.000Z',
          endDate: '2026-06-03T23:59:59.000Z',
          description: 'Weekend-only campaign.',
          isActive: true,
        ),
      );
      final OfferModel? updated = await service.updateOffer(
        id: 'offer-1',
        request: const OfferRequestModel(
          title: 'Weekend Discount',
          status: OfferStatus.inactive,
          isActive: false,
          reason: 'Provider paused offer.',
        ),
      );
      final bool deleted = await service.deleteOffer('offer-1');

      expect(repo.offerQueries, <Map<String, String>>[
        <String, String>{'limit': '20', 'status': 'ACTIVE'},
      ]);
      expect(repo.createBodies.single['itemId'], 'gift-1');
      expect(repo.createBodies.single['discountType'], 'PERCENTAGE');
      expect(repo.updateBodies.single['status'], 'INACTIVE');
      expect(offers.items.single.id, 'offer-1');
      expect(offers.items.single.titleKey, 'Weekend Discount');
      expect(offers.items.single.status, OfferStatus.active);
      expect(offers.total, 1);
      expect(detail?.id, 'offer-1');
      expect(created?.status, OfferStatus.scheduled);
      expect(updated?.status, OfferStatus.inactive);
      expect(deleted, isTrue);
    });

    test('controller loads and mutates offers without raw API handling', () async {
      final _FakeOffersService service = _FakeOffersService();
      final OffersController controller = OffersController(offersService: service);

      expect(controller.offers, isEmpty);
      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadOffers();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;
      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.offers.map((OfferModel offer) => offer.id), <String>['offer-1']);
      expect(controller.activeOffers.length, 1);

      final OfferModel? detail = await controller.loadOfferDetails('offer-1');
      expect(detail?.id, 'offer-1');
      expect(controller.selectedOffer?.id, 'offer-1');

      final OfferModel? created = await controller.createOffer(
        request: const OfferRequestModel(
          itemId: 'gift-1',
          title: 'Weekend Discount',
          discountType: OfferDiscountType.percentage,
          discountValue: 20,
          startDate: '2026-06-01T00:00:00.000Z',
        ),
      );
      expect(created?.id, 'offer-2');
      expect(controller.offers.map((OfferModel offer) => offer.id), <String>['offer-1', 'offer-2']);

      await controller.updateOffer(
        id: 'offer-1',
        request: const OfferRequestModel(status: OfferStatus.inactive, isActive: false),
      );
      expect(controller.offers.first.status, OfferStatus.inactive);

      final bool deleted = await controller.deleteOffer('offer-1');
      expect(deleted, isTrue);
      expect(service.deletedIds, <String>['offer-1']);
      expect(controller.offers.map((OfferModel offer) => offer.id), <String>['offer-2']);
    });
  });
}

String _offerListEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'offer-1',
        'title': 'Weekend Discount',
        'description': 'Weekend-only campaign.',
        'discountType': 'PERCENTAGE',
        'discountValue': 20,
        'status': 'ACTIVE',
        'isActive': true,
        'startDate': '2026-06-01T00:00:00.000Z',
        'endDate': '2026-06-03T23:59:59.000Z',
        'item': <String, dynamic>{
          'id': 'gift-1',
          'name': 'Luxury Perfume',
          'imageUrls': <String>['https://cdn.example.com/perfume.png'],
        },
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
  });
}

String _offerEnvelope({required String status}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'offer-1',
      'title': 'Weekend Discount',
      'description': 'Weekend-only campaign.',
      'discountType': 'PERCENTAGE',
      'discountValue': 20,
      'status': status,
      'isActive': status != 'INACTIVE',
      'startDate': '2026-06-01T00:00:00.000Z',
      'endDate': '2026-06-03T23:59:59.000Z',
    },
  });
}

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];
  final List<String> deleteRequests = <String>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    deleteRequests.add(url);
    return Success<Response>(Response('{"success":true}', 200));
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    return Success<Response>(Response('{"success":true,"data":[]}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return Success<Response>(Response('{}', 200));
  }

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubOffersRepo implements OffersRepo {
  final ApiResult<Response> offersResult;
  final ApiResult<Response> detailResult;
  final ApiResult<Response> createResult;
  final ApiResult<Response> updateResult;
  final ApiResult<Response> deleteResult;
  final List<Map<String, String>> offerQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> createBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> updateBodies = <Map<String, dynamic>>[];
  final List<String> deletedIds = <String>[];

  _StubOffersRepo({
    required this.offersResult,
    required this.detailResult,
    required this.createResult,
    required this.updateResult,
    required this.deleteResult,
  });

  @override
  Future<ApiResult<Response>> getOffers(Map<String, String> queryParams) async {
    offerQueries.add(queryParams);
    return offersResult;
  }

  @override
  Future<ApiResult<Response>> getOffer(String id) async => detailResult;

  @override
  Future<ApiResult<Response>> createOffer(Map<String, dynamic> body) async {
    createBodies.add(body);
    return createResult;
  }

  @override
  Future<ApiResult<Response>> updateOffer(String id, Map<String, dynamic> body) async {
    updateBodies.add(body);
    return updateResult;
  }

  @override
  Future<ApiResult<Response>> deleteOffer(String id) async {
    deletedIds.add(id);
    return deleteResult;
  }
}

class _FakeOffersService implements OffersService {
  final List<String> deletedIds = <String>[];

  @override
  Future<OfferListModel> getOffers({OfferQueryModel query = const OfferQueryModel()}) async {
    return OfferListModel(
      items: <OfferModel>[OffersData.offers.first.copyWith(id: 'offer-1', status: OfferStatus.active)],
      page: 1,
      limit: 20,
      total: 1,
      totalPages: 1,
    );
  }

  @override
  Future<OfferModel?> getOfferDetails(String id) async => OffersData.offers.first.copyWith(id: id);

  @override
  Future<OfferModel?> createOffer({required OfferRequestModel request}) async {
    return OffersData.offers.first.copyWith(id: 'offer-2', titleKey: request.title ?? 'Weekend Discount');
  }

  @override
  Future<OfferModel?> updateOffer({required String id, required OfferRequestModel request}) async {
    return OffersData.offers.first.copyWith(id: id, status: request.status ?? OfferStatus.active);
  }

  @override
  Future<bool> deleteOffer(String id) async {
    deletedIds.add(id);
    return true;
  }
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) {
    return other is _GetRequest && other.uri == uri && _mapEquals(other.queryParams, queryParams);
  }

  @override
  int get hashCode => Object.hash(uri, queryParams);
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return other is _BodyRequest && other.uri == uri && _mapEquals(other.body, body);
  }

  @override
  int get hashCode => Object.hash(uri, body);
}

bool _mapEquals(Map<dynamic, dynamic>? left, Map<dynamic, dynamic>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null) return false;
  if (left.length != right.length) return false;
  for (final MapEntry<dynamic, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
