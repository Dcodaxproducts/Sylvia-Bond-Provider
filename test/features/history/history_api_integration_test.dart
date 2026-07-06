import 'dart:convert';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_analytics_range.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_sort_option.dart';
import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/features/history/data/repository/history_repo.dart';
import 'package:sylvia_bond_provider/features/history/data/repository/history_repo_impl.dart';
import 'package:sylvia_bond_provider/features/history/domain/service/history_service.dart';
import 'package:sylvia_bond_provider/features/history/domain/service/history_service_impl.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('history API integration', () {
    test('repo calls provider history and analytics endpoints with primitive maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final HistoryRepo repo = HistoryRepoImpl(apiClient: apiClient);

      await repo.getOrderHistory(<String, String>{'limit': '20', 'status': 'COMPLETED'});
      await repo.getPerformance(<String, String>{'range': 'THIS_WEEK'});
      await repo.getRevenueAnalytics(<String, String>{'range': 'WEEKLY'});
      await repo.getRatingsAnalytics();
      await repo.getRecentOrders(<String, String>{'limit': '5'});
      await repo.exportOrders(<String, String>{'format': 'CSV'});

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerOrdersHistory, <String, String>{
          'limit': '20',
          'status': 'COMPLETED',
        }),
        const _GetRequest(Endpoints.providerOrdersPerformance, <String, String>{'range': 'THIS_WEEK'}),
        const _GetRequest(Endpoints.providerOrdersRevenueAnalytics, <String, String>{'range': 'WEEKLY'}),
        const _GetRequest(Endpoints.providerOrdersRatingsAnalytics, null),
        const _GetRequest(Endpoints.providerOrdersRecent, <String, String>{'limit': '5'}),
        const _GetRequest(Endpoints.providerOrdersExport, <String, String>{'format': 'CSV'}),
      ]);
    });

    test('service parses provider history envelopes into current history data facade', () async {
      final _StubHistoryRepo repo = _StubHistoryRepo(
        historyResult: Success<Response>(Response(_historyEnvelope(), 200)),
        performanceResult: Success<Response>(Response(_performanceEnvelope(), 200)),
        revenueResult: Success<Response>(Response(_revenueEnvelope(), 200)),
        ratingsResult: Success<Response>(Response(_ratingsEnvelope(), 200)),
        recentResult: Success<Response>(Response(_recentEnvelope(), 200)),
        exportResult: Success<Response>(Response(_exportCsv(), 200)),
      );
      final HistoryService service = HistoryServiceImpl(historyRepo: repo);

      final HistoryData data = await service.getHistoryData(
        historyQuery: const HistoryQueryModel(limit: 20, status: HistoryOrderStatus.completed),
        performanceQuery: const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
        revenueQuery: const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
        recentLimit: 5,
      );
      final String? csv = await service.exportOrders(
        query: const HistoryExportQueryModel(status: HistoryOrderStatus.completed),
      );

      expect(repo.historyQueries.single, <String, String>{'limit': '20', 'status': 'COMPLETED'});
      expect(repo.performanceQueries.single, <String, String>{'range': 'THIS_WEEK'});
      expect(repo.revenueQueries.single, <String, String>{'range': 'WEEKLY'});
      expect(repo.recentQueries.single, <String, String>{'limit': '5'});
      expect(repo.exportQueries.single, <String, String>{'status': 'COMPLETED', 'format': 'CSV'});
      expect(data.completionRate, '88.5%');
      expect(data.completionTargetKey, 'Target: 95.0%');
      expect(data.completionDelta, '+2.1%');
      expect(data.weeklyRevenue, 'PKR 12,450.50');
      expect(data.analyticsRevenue, 'PKR 4,200.00');
      expect(data.analyticsRevenueDelta, '+8.4%');
      expect(data.rating, '4.8');
      expect(data.ratingSubtitleKey, 'Based on 128 reviews');
      expect(data.revenuePoints.map((HistoryChartPointModel point) => point.valueLabel), <String>[
        'PKR 1,800.00',
        'PKR 4,200.00',
      ]);
      expect(data.analyticsBars.length, 2);
      expect(data.ratings.first.labelKey, 'five_stars');
      expect(data.ratings.first.percent, '85%');
      expect(data.orders.single.idKey, 'ORD-1204');
      expect(data.orders.single.status, HistoryOrderStatus.completed);
      expect(csv, contains('Order Number'));
    });

    test('service loads independent history slices in parallel and preserves partial success', () async {
      final _ParallelHistoryRepo repo = _ParallelHistoryRepo(
        historyResult: Success<Response>(Response(_historyEnvelope(), 200)),
        performanceResult: Success<Response>(Response(_performanceEnvelope(), 200)),
        revenueResult: Success<Response>(Response(_revenueEnvelope(), 200)),
        ratingsResult: const Failure<Response>('ratings unavailable'),
        recentResult: Success<Response>(Response(_recentEnvelope(), 200)),
        exportResult: Success<Response>(Response(_exportCsv(), 200)),
      );
      final HistoryService service = HistoryServiceImpl(historyRepo: repo);

      final Future<HistoryData> pendingData = service.getHistoryData();
      await Future<void>.delayed(Duration.zero);

      expect(repo.startedCalls, <String>['history', 'recent', 'performance', 'revenue', 'ratings']);

      repo.completeAll();
      final HistoryData data = await pendingData;

      expect(data.completionRate, '88.5%');
      expect(data.analyticsRevenue, 'PKR 4,200.00');
      expect(data.orders.single.idKey, 'ORD-1204');
      expect(data.rating, HistoryData.empty().rating);
      expect(data.ratings, isEmpty);
    });

    test('controller loads history, sends separate filter queries, and stores export', () async {
      final _FakeHistoryService service = _FakeHistoryService();
      final HistoryController controller = HistoryController(historyService: service);

      expect(controller.data.completionRate, HistoryData.empty().completionRate);
      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadHistory();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.data.completionRate, '88.5%');
      expect(controller.visibleOrders.length, 2);
      expect(service.fullHistoryQueries.single.limit, 10);
      expect(service.fullPerformanceQueries.single.range, 'THIS_WEEK');
      expect(service.fullRevenueQueries.single.range, 'WEEKLY');

      await controller.selectStatus(HistoryOrderStatus.completed);
      expect(controller.selectedStatus, HistoryOrderStatus.completed);
      expect(service.orderHistoryQueries.last.status, HistoryOrderStatus.completed);
      expect(service.orderHistoryQueries.last.limit, 10);

      await controller.updateSearchQuery('ORD-1204');
      expect(service.orderHistoryQueries.last.search, 'ORD-1204');

      await controller.selectSortOption(HistorySortOption.amountDesc);
      expect(service.orderHistoryQueries.last.sortBy, 'amount');
      expect(service.orderHistoryQueries.last.sortOrder, 'DESC');

      await controller.setDateRange(
        fromDate: DateTime.utc(2026, 10),
        toDate: DateTime.utc(2026, 10, 31, 23, 59, 59, 999),
      );
      expect(service.orderHistoryQueries.last.fromDate, '2026-10-01T00:00:00.000Z');
      expect(service.orderHistoryQueries.last.toDate, '2026-10-31T23:59:59.999Z');

      await controller.selectAnalyticsRange(HistoryAnalyticsRange.thisMonth);
      expect(controller.selectedAnalyticsRange, HistoryAnalyticsRange.thisMonth);
      expect(service.analyticsPerformanceQueries.single.range, 'THIS_MONTH');
      expect(service.analyticsRevenueQueries.single.range, 'MONTHLY');

      final String? csv = await controller.exportOrders(
        query: const HistoryExportQueryModel(status: HistoryOrderStatus.completed),
      );
      expect(csv, _exportCsv());
      expect(controller.exportCsv, _exportCsv());
      expect(service.exportQueries.single.status, HistoryOrderStatus.completed);
    });
  });
}

String _historyEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'provider-order-1204',
        'orderNumber': 'ORD-1204',
        'status': 'COMPLETED',
        'amount': 142.5,
        'currency': 'PKR',
        'createdAt': '2026-10-24T10:45:00.000Z',
        'customer': <String, dynamic>{'name': 'Sarah Jenkins'},
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
  });
}

String _performanceEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'completionRate': 88.5,
      'completionRateTarget': 95,
      'completionDelta': 2.1,
      'weeklyRevenue': 12450.5,
      'weeklyRevenueDelta': 8.4,
      'totalOrders': 28,
      'completedOrders': 24,
      'pendingOrders': 3,
      'cancelledOrders': 1,
      'currency': 'PKR',
    },
  });
}

String _revenueEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'totalRevenue': 4200,
      'currency': 'PKR',
      'deltaPercent': 8.4,
      'points': <Map<String, dynamic>>[
        <String, dynamic>{'label': 'Mon', 'value': 1800},
        <String, dynamic>{'label': 'Tue', 'value': 4200},
      ],
    },
  });
}

String _ratingsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'averageRating': 4.8,
      'reviewCount': 128,
      'distribution': <String, dynamic>{'1': 1, '2': 1, '3': 4, '4': 13, '5': 109},
    },
  });
}

String _recentEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'provider-order-1204',
        'orderNumber': 'ORD-1204',
        'status': 'COMPLETED',
        'amount': 142.5,
        'currency': 'PKR',
        'createdAt': '2026-10-24T10:45:00.000Z',
      },
    ],
  });
}

String _exportCsv() => '"Order Number","Customer","Status","Amount","Currency","Created At"';

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];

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
    getRequests.add(_GetRequest(uri, queryParams));
    return Success<Response>(Response('{"success":true,"data":[]}', 200));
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

class _StubHistoryRepo implements HistoryRepo {
  final ApiResult<Response> historyResult;
  final ApiResult<Response> performanceResult;
  final ApiResult<Response> revenueResult;
  final ApiResult<Response> ratingsResult;
  final ApiResult<Response> recentResult;
  final ApiResult<Response> exportResult;
  final List<Map<String, String>> historyQueries = <Map<String, String>>[];
  final List<Map<String, String>> performanceQueries = <Map<String, String>>[];
  final List<Map<String, String>> revenueQueries = <Map<String, String>>[];
  final List<Map<String, String>> recentQueries = <Map<String, String>>[];
  final List<Map<String, String>> exportQueries = <Map<String, String>>[];

  _StubHistoryRepo({
    required this.historyResult,
    required this.performanceResult,
    required this.revenueResult,
    required this.ratingsResult,
    required this.recentResult,
    required this.exportResult,
  });

  @override
  Future<ApiResult<Response>> getOrderHistory(Map<String, String> queryParams) async {
    historyQueries.add(queryParams);
    return historyResult;
  }

  @override
  Future<ApiResult<Response>> getPerformance(Map<String, String> queryParams) async {
    performanceQueries.add(queryParams);
    return performanceResult;
  }

  @override
  Future<ApiResult<Response>> getRevenueAnalytics(Map<String, String> queryParams) async {
    revenueQueries.add(queryParams);
    return revenueResult;
  }

  @override
  Future<ApiResult<Response>> getRatingsAnalytics() async => ratingsResult;

  @override
  Future<ApiResult<Response>> getRecentOrders(Map<String, String> queryParams) async {
    recentQueries.add(queryParams);
    return recentResult;
  }

  @override
  Future<ApiResult<Response>> exportOrders(Map<String, String> queryParams) async {
    exportQueries.add(queryParams);
    return exportResult;
  }
}

class _ParallelHistoryRepo implements HistoryRepo {
  final ApiResult<Response> historyResult;
  final ApiResult<Response> performanceResult;
  final ApiResult<Response> revenueResult;
  final ApiResult<Response> ratingsResult;
  final ApiResult<Response> recentResult;
  final ApiResult<Response> exportResult;
  final List<String> startedCalls = <String>[];

  final Completer<ApiResult<Response>> _historyCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _performanceCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _revenueCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _ratingsCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _recentCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _exportCompleter = Completer<ApiResult<Response>>();

  _ParallelHistoryRepo({
    required this.historyResult,
    required this.performanceResult,
    required this.revenueResult,
    required this.ratingsResult,
    required this.recentResult,
    required this.exportResult,
  });

  void completeAll() {
    _historyCompleter.complete(historyResult);
    _recentCompleter.complete(recentResult);
    _performanceCompleter.complete(performanceResult);
    _revenueCompleter.complete(revenueResult);
    _ratingsCompleter.complete(ratingsResult);
    _exportCompleter.complete(exportResult);
  }

  @override
  Future<ApiResult<Response>> getOrderHistory(Map<String, String> queryParams) {
    startedCalls.add('history');
    return _historyCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getPerformance(Map<String, String> queryParams) {
    startedCalls.add('performance');
    return _performanceCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getRevenueAnalytics(Map<String, String> queryParams) {
    startedCalls.add('revenue');
    return _revenueCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getRatingsAnalytics() {
    startedCalls.add('ratings');
    return _ratingsCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getRecentOrders(Map<String, String> queryParams) {
    startedCalls.add('recent');
    return _recentCompleter.future;
  }

  @override
  Future<ApiResult<Response>> exportOrders(Map<String, String> queryParams) {
    startedCalls.add('export');
    return _exportCompleter.future;
  }
}

class _FakeHistoryService implements HistoryService {
  final List<HistoryQueryModel> fullHistoryQueries = <HistoryQueryModel>[];
  final List<HistoryAnalyticsQueryModel> fullPerformanceQueries = <HistoryAnalyticsQueryModel>[];
  final List<HistoryAnalyticsQueryModel> fullRevenueQueries = <HistoryAnalyticsQueryModel>[];
  final List<HistoryQueryModel> orderHistoryQueries = <HistoryQueryModel>[];
  final List<HistoryAnalyticsQueryModel> analyticsPerformanceQueries = <HistoryAnalyticsQueryModel>[];
  final List<HistoryAnalyticsQueryModel> analyticsRevenueQueries = <HistoryAnalyticsQueryModel>[];
  final List<HistoryExportQueryModel> exportQueries = <HistoryExportQueryModel>[];

  @override
  Future<HistoryData> getHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    int recentLimit = 10,
  }) async {
    fullHistoryQueries.add(historyQuery);
    fullPerformanceQueries.add(performanceQuery);
    fullRevenueQueries.add(revenueQuery);
    await Future<void>.delayed(Duration.zero);
    return _data();
  }

  @override
  Future<HistoryData> getOrderHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    int recentLimit = 10,
    required HistoryData fallback,
  }) async {
    orderHistoryQueries.add(historyQuery);
    await Future<void>.delayed(Duration.zero);
    return _data();
  }

  @override
  Future<HistoryData> getAnalyticsData({
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    required HistoryData fallback,
  }) async {
    analyticsPerformanceQueries.add(performanceQuery);
    analyticsRevenueQueries.add(revenueQuery);
    await Future<void>.delayed(Duration.zero);
    return _data();
  }

  HistoryData _data() {
    return HistoryFixtureData.data.copyWith(
      completionRate: '88.5%',
      orders: <HistoryOrderModel>[
        HistoryFixtureData.data.orders.first.copyWith(
          id: 'provider-order-1204',
          idKey: 'ORD-1204',
          status: HistoryOrderStatus.completed,
        ),
        HistoryFixtureData.data.orders.last.copyWith(
          id: 'provider-order-1208',
          idKey: 'ORD-1208',
          status: HistoryOrderStatus.pending,
        ),
      ],
    );
  }

  @override
  Future<String?> exportOrders({HistoryExportQueryModel query = const HistoryExportQueryModel()}) async {
    exportQueries.add(query);
    return _exportCsv();
  }
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) =>
      other is _GetRequest && other.uri == uri && mapEquals<String, String>(other.queryParams, queryParams);

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => 'GET $uri $queryParams';
}
