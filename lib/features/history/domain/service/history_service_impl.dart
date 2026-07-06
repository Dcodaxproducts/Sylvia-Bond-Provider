import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

import '../../data/model/models.dart';
import '../../data/repository/history_repo.dart';
import 'history_service.dart';

class HistoryServiceImpl implements HistoryService {
  final HistoryRepo historyRepo;

  const HistoryServiceImpl({required this.historyRepo});

  @override
  Future<HistoryData> getHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    int recentLimit = 10,
  }) async {
    final Future<HistoryListModel> historyFuture = _getOrderHistory(query: historyQuery);
    final Future<HistoryListModel> recentFuture = _getRecentOrders(recentLimit: recentLimit);
    final Future<HistoryPerformanceModel?> performanceFuture = _getPerformance(query: performanceQuery);
    final Future<HistoryRevenueModel?> revenueFuture = _getRevenueAnalytics(query: revenueQuery);
    final Future<HistoryRatingsModel?> ratingsFuture = _getRatingsAnalytics();

    final HistoryListModel history = await historyFuture;
    final HistoryListModel recent = await recentFuture;
    final HistoryPerformanceModel? performance = await performanceFuture;
    final HistoryRevenueModel? revenue = await revenueFuture;
    final HistoryRatingsModel? ratings = await ratingsFuture;
    final List<HistoryOrderModel> orders = _ordersForQuery(
      history: history,
      recent: recent,
      query: historyQuery,
    );

    return HistoryData.fromPartialApi(
      performance: performance,
      revenue: revenue,
      ratings: ratings,
      orders: orders,
      fallback: HistoryData.empty(),
    );
  }

  @override
  Future<HistoryData> getOrderHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    int recentLimit = 10,
    required HistoryData fallback,
  }) async {
    final Future<HistoryListModel> historyFuture = _getOrderHistory(query: historyQuery);
    final Future<HistoryListModel> recentFuture = historyQuery.hasActiveFilters
        ? Future<HistoryListModel>.value(const HistoryListModel(items: <HistoryOrderModel>[]))
        : _getRecentOrders(recentLimit: recentLimit);

    final HistoryListModel history = await historyFuture;
    final HistoryListModel recent = await recentFuture;
    final List<HistoryOrderModel> orders = _ordersForQuery(
      history: history,
      recent: recent,
      query: historyQuery,
    );

    return fallback.copyWith(orders: orders);
  }

  @override
  Future<HistoryData> getAnalyticsData({
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    required HistoryData fallback,
  }) async {
    final Future<HistoryPerformanceModel?> performanceFuture = _getPerformance(query: performanceQuery);
    final Future<HistoryRevenueModel?> revenueFuture = _getRevenueAnalytics(query: revenueQuery);

    final HistoryPerformanceModel? performance = await performanceFuture;
    final HistoryRevenueModel? revenue = await revenueFuture;

    return HistoryData.fromPartialApi(
      performance: performance,
      revenue: revenue,
      ratings: null,
      orders: fallback.orders,
      fallback: fallback,
    );
  }

  @override
  Future<String?> exportOrders({HistoryExportQueryModel query = const HistoryExportQueryModel()}) async {
    final ApiResult<Response> result = await historyRepo.exportOrders(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      return response.body;
    }
    return null;
  }

  Future<HistoryListModel> _getOrderHistory({required HistoryQueryModel query}) async {
    final ApiResult<Response> result = await historyRepo.getOrderHistory(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Object? body = _decode(response.body);
      if (body is Map<String, dynamic>) {
        return HistoryListModel.fromJson(body);
      }
    }
    return const HistoryListModel(items: <HistoryOrderModel>[], total: 0);
  }

  Future<HistoryListModel> _getRecentOrders({required int recentLimit}) async {
    final ApiResult<Response> result = await historyRepo.getRecentOrders(<String, String>{
      'limit': recentLimit.toString(),
    });
    if (result case Success(data: final Response response)) {
      final Object? body = _decode(response.body);
      if (body is Map<String, dynamic>) {
        final Object? data = body['data'];
        if (data is List<dynamic>) {
          return HistoryListModel.fromDataList(data);
        }
      }
    }
    return const HistoryListModel(items: <HistoryOrderModel>[]);
  }

  List<HistoryOrderModel> _ordersForQuery({
    required HistoryListModel history,
    required HistoryListModel recent,
    required HistoryQueryModel query,
  }) {
    if (query.hasActiveFilters) {
      return history.items;
    }

    return recent.items.isNotEmpty ? recent.items : history.items;
  }

  Future<HistoryPerformanceModel?> _getPerformance({required HistoryAnalyticsQueryModel query}) async {
    final ApiResult<Response> result = await historyRepo.getPerformance(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return HistoryPerformanceModel.fromJson(data);
      }
    }
    return null;
  }

  Future<HistoryRevenueModel?> _getRevenueAnalytics({required HistoryAnalyticsQueryModel query}) async {
    final ApiResult<Response> result = await historyRepo.getRevenueAnalytics(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return HistoryRevenueModel.fromJson(data);
      }
    }
    return null;
  }

  Future<HistoryRatingsModel?> _getRatingsAnalytics() async {
    final ApiResult<Response> result = await historyRepo.getRatingsAnalytics();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return HistoryRatingsModel.fromJson(data);
      }
    }
    return null;
  }

  Map<String, dynamic>? _decodeDataMap(String body) {
    final Object? decoded = _decode(body);
    if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
      return decoded['data'] as Map<String, dynamic>;
    }
    return null;
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
}
