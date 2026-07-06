import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/data/repository/ratings_repo.dart';
import 'package:sylvia_bond_provider/features/ratings/data/repository/ratings_repo_impl.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/service/ratings_service.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/service/ratings_service_impl.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('ratings API integration', () {
    test('repo calls provider review endpoints with maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final RatingsRepo repo = RatingsRepoImpl(apiClient: apiClient);

      await repo.getSummary();
      await repo.getFilterOptions();
      await repo.getReviews(<String, String>{'limit': '5', 'hasResponse': 'false'});
      await repo.getReview('review-1');
      await repo.createResponse('review-1', <String, dynamic>{'body': 'Thank you.'});
      await repo.updateResponse('review-1', <String, dynamic>{'body': 'Updated response.'});
      await repo.deleteResponse('review-1');

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerReviewsSummary, null),
        const _GetRequest(Endpoints.providerReviewsFilterOptions, null),
        const _GetRequest(Endpoints.providerReviews, <String, String>{'limit': '5', 'hasResponse': 'false'}),
        const _GetRequest('${Endpoints.providerReviews}/review-1', null),
      ]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerReviews}/review-1/response', <String, dynamic>{
          'body': 'Thank you.',
        }),
      ]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerReviews}/review-1/response', <String, dynamic>{
          'body': 'Updated response.',
        }),
      ]);
      expect(apiClient.deleteRequests, <String>['${Endpoints.providerReviews}/review-1/response']);
    });

    test('service parses review envelopes and serializes response request models', () async {
      final _StubRatingsRepo repo = _StubRatingsRepo(
        summaryResult: Success<Response>(Response(_summaryEnvelope(), 200)),
        filterOptionsResult: Success<Response>(Response(_filterOptionsEnvelope(), 200)),
        reviewsResult: Success<Response>(Response(_reviewsEnvelope(), 200)),
        detailResult: Success<Response>(Response(_reviewEnvelope(hasResponse: true), 200)),
        responseResult: Success<Response>(Response(_reviewEnvelope(hasResponse: true), 200)),
        deleteResponseResult: Success<Response>(Response(_deleteEnvelope(), 200)),
      );
      final RatingsService service = RatingsServiceImpl(ratingsRepo: repo);

      final RatingsData data = await service.getRatingsData(
        query: const ReviewQueryModel(limit: 5, status: ReviewStatus.newReview),
      );
      final ReviewModel? detail = await service.getReviewDetails('review-1');
      final ReviewModel? createdResponse = await service.createResponse(
        id: 'review-1',
        request: const ReviewResponseRequestModel(body: 'Thank you.'),
      );
      final ReviewModel? updatedResponse = await service.updateResponse(
        id: 'review-1',
        request: const ReviewResponseRequestModel(body: 'Updated response.'),
      );
      final bool deleted = await service.deleteResponse('review-1');

      expect(repo.reviewQueries.single, <String, String>{'limit': '5', 'hasResponse': 'false'});
      expect(data.averageRating, '4.5');
      expect(data.reviewCountLabelKey, 'based_on_12_reviews');
      expect(data.breakdown.first.stars, 5);
      expect(data.breakdown.first.percent, '67%');
      expect(
        data.filterOptions.map((ReviewFilterOptionModel option) => option.key),
        contains('WITHOUT_RESPONSE'),
      );
      expect(data.reviews.single.id, 'review-1');
      expect(data.reviews.single.customerNameKey, 'Sarah Jenkins');
      expect(data.reviews.single.bodyKey, 'Great packaging and fast delivery.');
      expect(data.reviews.single.status, ReviewStatus.newReview);
      expect(detail?.status, ReviewStatus.replied);
      expect(repo.responseBodies, <Map<String, dynamic>>[
        <String, dynamic>{'body': 'Thank you.'},
        <String, dynamic>{'body': 'Updated response.'},
      ]);
      expect(createdResponse?.responseKey, 'Thank you for your kind words.');
      expect(updatedResponse?.responseKey, 'Thank you for your kind words.');
      expect(deleted, isTrue);
    });

    test('controller loads reviews and submits provider responses', () async {
      final _FakeRatingsService service = _FakeRatingsService();
      final RatingsController controller = RatingsController(ratingsService: service);

      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadRatings();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.data.averageRating, '4.5');
      expect(controller.visibleReviews.single.id, 'review-1');
      expect(controller.hasMoreReviews, isTrue);

      final bool saved = await controller.saveReply('review-1', 'Thank you.');

      expect(saved, isTrue);
      expect(controller.isSavingResponse, isFalse);
      expect(controller.replyFor('review-1'), 'Thank you.');
      expect(service.responses.single.body, 'Thank you.');

      final bool deleted = await controller.deleteReply('review-1');

      expect(deleted, isTrue);
      expect(controller.replyFor('review-1'), isNull);

      controller.selectFilter(ReviewStatus.replied);
      await Future<void>.delayed(Duration.zero);

      expect(service.queries.last.status, ReviewStatus.replied);
      expect(service.queries.last.page, 1);
      expect(controller.visibleReviews.single.id, 'review-replied-1');

      await controller.loadMoreReviews();

      expect(service.queries.last.status, ReviewStatus.replied);
      expect(service.queries.last.page, 2);
      expect(controller.visibleReviews.map((ReviewModel review) => review.id), <String>[
        'review-replied-1',
        'review-replied-2',
      ]);
      expect(controller.hasMoreReviews, isFalse);
    });

    test('ratings layers follow repository/service responsibilities', () {
      expect(File('lib/features/ratings/data/model/ratings_models.dart').existsSync(), isFalse);
      expect(File('lib/features/ratings/data/model/models.dart').existsSync(), isTrue);

      final Iterable<File> modelFiles = Directory(
        'lib/features/ratings/data/model',
      ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final Iterable<String> fileNames = modelFiles.map((File file) => file.uri.pathSegments.last);
      final String modelBarrel = File('lib/features/ratings/data/model/models.dart').readAsStringSync();
      final String repoSource = File(
        'lib/features/ratings/data/repository/ratings_repo.dart',
      ).readAsStringSync();
      final String repoImplSource = File(
        'lib/features/ratings/data/repository/ratings_repo_impl.dart',
      ).readAsStringSync();
      final String serviceSource = Directory(
        'lib/features/ratings/domain/service',
      ).listSync().whereType<File>().map((File file) => file.readAsStringSync()).join('\n');
      final String controllerSource = File(
        'lib/features/ratings/presentation/controller/ratings_controller.dart',
      ).readAsStringSync();
      final String bindingSource = File(
        'lib/features/ratings/domain/binding/ratings_binding.dart',
      ).readAsStringSync();

      expect(
        fileNames,
        containsAll(<String>[
          'models.dart',
          'data_model.dart',
          'review_model.dart',
          'breakdown_model.dart',
          'filter_option_model.dart',
          'query_model.dart',
          'response_request_model.dart',
        ]),
      );
      expect(fileNames, isNot(contains('chat_message_model.dart')));
      expect(fileNames, isNot(contains('chat_thread_model.dart')));
      expect(File('lib/features/chat/data/model/chat_message_model.dart').existsSync(), isTrue);
      expect(File('lib/features/chat/data/model/chat_thread_model.dart').existsSync(), isTrue);
      expect(File('lib/features/chat/domain/binding/chat_binding.dart').existsSync(), isTrue);
      expect(File('lib/features/chat/presentation/controller/chat_controller.dart').existsSync(), isTrue);
      expect(fileNames.where((String name) => name.endsWith('_models.dart')), isEmpty);
      expect(modelBarrel, isNot(contains('class ')));
      expect(repoSource, isNot(contains('RequestModel')));
      expect(repoSource, isNot(contains('RatingsData')));
      expect(repoSource, isNot(contains('ReviewModel')));
      expect(repoImplSource, isNot(contains('.toJson()')));

      for (final String forbidden in <String>[
        'ApiClient',
        'SharedPreferences',
        'SharedKeys',
        'updateHeader',
      ]) {
        expect(serviceSource, isNot(contains(forbidden)));
        expect(controllerSource, isNot(contains(forbidden)));
      }

      expect(controllerSource, isNot(contains('TextEditingController')));
      expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
      expect(bindingSource, contains('RatingsRepoImpl(apiClient: Get.find())'));
    });
  });
}

String _summaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'averageRating': 4.5,
      'reviewCount': 12,
      'distribution': <String, dynamic>{'5': 8, '4': 2, '3': 1, '2': 1, '1': 0},
    },
  });
}

String _filterOptionsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'ratings': <int>[5, 4, 3, 2, 1],
      'responseFilters': <Map<String, dynamic>>[
        <String, dynamic>{'key': 'ALL', 'label': 'All'},
        <String, dynamic>{'key': 'WITH_RESPONSE', 'label': 'Responded'},
        <String, dynamic>{'key': 'WITHOUT_RESPONSE', 'label': 'Needs Reply'},
      ],
    },
  });
}

String _reviewsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[_reviewJson(hasResponse: false)],
    'meta': <String, dynamic>{'page': 1, 'limit': 5, 'total': 1, 'totalPages': 1},
  });
}

String _reviewEnvelope({required bool hasResponse}) {
  return jsonEncode(<String, dynamic>{'success': true, 'data': _reviewJson(hasResponse: hasResponse)});
}

Map<String, dynamic> _reviewJson({required bool hasResponse}) {
  return <String, dynamic>{
    'id': 'review-1',
    'rating': 5,
    'comment': 'Great packaging and fast delivery.',
    'createdAt': '2026-06-24T09:30:00.000Z',
    'likes': 4,
    'order': <String, dynamic>{'orderNumber': 'ORD-88421'},
    'customer': <String, dynamic>{'name': 'Sarah Jenkins', 'avatarUrl': ''},
    'response': hasResponse
        ? <String, dynamic>{'body': 'Thank you for your kind words.', 'createdAt': '2026-06-24T10:00:00.000Z'}
        : null,
  };
}

String _deleteEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'deleted': true},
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
    return Success<Response>(Response('{}', 200));
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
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
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubRatingsRepo implements RatingsRepo {
  final ApiResult<Response> summaryResult;
  final ApiResult<Response> filterOptionsResult;
  final ApiResult<Response> reviewsResult;
  final ApiResult<Response> detailResult;
  final ApiResult<Response> responseResult;
  final ApiResult<Response> deleteResponseResult;
  final List<Map<String, String>> reviewQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> responseBodies = <Map<String, dynamic>>[];

  _StubRatingsRepo({
    required this.summaryResult,
    required this.filterOptionsResult,
    required this.reviewsResult,
    required this.detailResult,
    required this.responseResult,
    required this.deleteResponseResult,
  });

  @override
  Future<ApiResult<Response>> createResponse(String id, Map<String, dynamic> body) async {
    responseBodies.add(body);
    return responseResult;
  }

  @override
  Future<ApiResult<Response>> deleteResponse(String id) async => deleteResponseResult;

  @override
  Future<ApiResult<Response>> getFilterOptions() async => filterOptionsResult;

  @override
  Future<ApiResult<Response>> getReview(String id) async => detailResult;

  @override
  Future<ApiResult<Response>> getReviews(Map<String, String> queryParams) async {
    reviewQueries.add(queryParams);
    return reviewsResult;
  }

  @override
  Future<ApiResult<Response>> getSummary() async => summaryResult;

  @override
  Future<ApiResult<Response>> updateResponse(String id, Map<String, dynamic> body) async {
    responseBodies.add(body);
    return responseResult;
  }
}

class _FakeRatingsService implements RatingsService {
  final List<ReviewResponseRequestModel> responses = <ReviewResponseRequestModel>[];
  final List<ReviewQueryModel> queries = <ReviewQueryModel>[];

  @override
  Future<ReviewModel?> createResponse({
    required String id,
    required ReviewResponseRequestModel request,
  }) async {
    responses.add(request);
    return ReviewModel.empty().copyWith(id: id, responseKey: request.body, isNew: false);
  }

  @override
  Future<bool> deleteResponse(String id) async => true;

  @override
  Future<ReviewModel?> getReviewDetails(String id) async => ReviewModel.empty().copyWith(id: id);

  @override
  Future<RatingsData> getRatingsData({ReviewQueryModel query = const ReviewQueryModel(limit: 10)}) async {
    queries.add(query);
    final int page = query.page ?? 1;
    final String statusPrefix = query.status == ReviewStatus.replied ? 'review-replied' : 'review';
    return RatingsFixtureData.data.copyWith(
      averageRating: '4.5',
      reviewCountLabelKey: 'based_on_12_reviews',
      page: page,
      totalPages: 2,
      reviews: <ReviewModel>[
        ReviewModel.empty().copyWith(
          id: '$statusPrefix-$page',
          isNew: query.status != ReviewStatus.replied,
          responseKey: query.status == ReviewStatus.replied ? 'Provider response.' : null,
        ),
      ],
    );
  }

  @override
  Future<ReviewModel?> updateResponse({
    required String id,
    required ReviewResponseRequestModel request,
  }) async {
    responses.add(request);
    return ReviewModel.empty().copyWith(id: id, responseKey: request.body, isNew: false);
  }
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _GetRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _stringMapEquals(queryParams, other.queryParams);

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => '_GetRequest(uri: $uri, queryParams: $queryParams)';
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BodyRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _dynamicMapEquals(body, other.body);

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));

  @override
  String toString() => '_BodyRequest(uri: $uri, body: $body)';
}

bool _stringMapEquals(Map<String, String>? left, Map<String, String>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null || left.length != right.length) return false;
  for (final MapEntry<String, String> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

bool _dynamicMapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
