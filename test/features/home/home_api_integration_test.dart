import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/data/repository/home_repo.dart';
import 'package:sylvia_bond_provider/features/home/data/repository/home_repo_impl.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service_impl.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';

void main() {
  group('home dashboard API integration', () {
    test('repo calls provider dashboard endpoint', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final HomeRepo repo = HomeRepoImpl(apiClient: apiClient);

      await repo.getDashboard();

      expect(apiClient.getUris, <String>[Endpoints.providerDashboard]);
    });

    test('service parses provider dashboard envelope into home dashboard model', () async {
      final HomeService service = HomeServiceImpl(
        homeRepo: _StubHomeRepo(
          result: Success<Response>(
            Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'message': 'Provider dashboard fetched successfully.',
                'data': <String, dynamic>{
                  'provider': <String, dynamic>{
                    'id': 'provider-1',
                    'businessName': 'Shafique QA Provider Store',
                    'avatarUrl': null,
                    'approvalStatus': 'APPROVED',
                    'status': 'ACTIVE',
                  },
                  'operationalSummary': <String, dynamic>{
                    'todayOrders': 3,
                    'pendingOrders': 2,
                    'activeOffers': 1,
                    'totalItems': 9,
                  },
                  'performance': <String, dynamic>{
                    'range': 'WEEKLY',
                    'labels': <String>['Mon', 'Tue', 'Wed'],
                    'values': <int>[4, 8, 6],
                    'currency': 'PKR',
                  },
                  'recentOrders': <Map<String, dynamic>>[],
                },
              }),
              200,
            ),
          ),
        ),
      );

      final HomeDashboardModel dashboard = await service.getDashboard();

      expect(dashboard.provider.businessName, 'Shafique QA Provider Store');
      expect(dashboard.operationalSummary.todayOrders, 3);
      expect(dashboard.operationalSummary.pendingOrders, 2);
      expect(dashboard.operationalSummary.activeOffers, 1);
      expect(dashboard.operationalSummary.totalItems, 9);
      expect(dashboard.performance.labels, <String>['Mon', 'Tue', 'Wed']);
      expect(dashboard.performance.values, <double>[4, 8, 6]);
      expect(dashboard.performance.currency, 'PKR');
      expect(dashboard.metrics.map((HomeMetricModel metric) => metric.value), <String>['3', '2', '1', '9']);
      expect(dashboard.recentOrders, isEmpty);
    });

    test('controller exposes loading state and loaded dashboard data', () async {
      final HomeDashboardModel dashboard = HomeDashboardModel.empty().copyWith(
        provider: const HomeProviderModel(businessName: 'Live Store'),
        operationalSummary: const HomeOperationalSummaryModel(
          todayOrders: 5,
          pendingOrders: 4,
          activeOffers: 3,
          totalItems: 2,
        ),
      );
      final HomeController controller = HomeController(homeService: _FakeHomeService(dashboard));

      expect(controller.dashboard.provider.businessName, isEmpty);
      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadDashboard();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.dashboard.provider.businessName, 'Live Store');
      expect(controller.dashboard.metrics.map((HomeMetricModel metric) => metric.value), <String>[
        '5',
        '4',
        '3',
        '2',
      ]);
    });
  });
}

class _RecordingApiClient implements ApiClient {
  final List<String> getUris = <String>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getUris.add(uri);
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubHomeRepo implements HomeRepo {
  final ApiResult<Response> result;

  const _StubHomeRepo({required this.result});

  @override
  Future<ApiResult<Response>> getDashboard() async => result;
}

class _FakeHomeService implements HomeService {
  final HomeDashboardModel dashboard;

  const _FakeHomeService(this.dashboard);

  @override
  Future<HomeDashboardModel> getDashboard() async {
    await Future<void>.delayed(Duration.zero);
    return dashboard;
  }
}
