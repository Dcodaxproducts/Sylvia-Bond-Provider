import '../../data/model/models.dart';

abstract class HistoryService {
  Future<HistoryData> getHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    int recentLimit = 10,
  });

  Future<HistoryData> getOrderHistoryData({
    HistoryQueryModel historyQuery = const HistoryQueryModel(limit: 10),
    int recentLimit = 10,
    required HistoryData fallback,
  });

  Future<HistoryData> getAnalyticsData({
    HistoryAnalyticsQueryModel performanceQuery = const HistoryAnalyticsQueryModel(range: 'THIS_WEEK'),
    HistoryAnalyticsQueryModel revenueQuery = const HistoryAnalyticsQueryModel(range: 'WEEKLY'),
    required HistoryData fallback,
  });

  Future<String?> exportOrders({HistoryExportQueryModel query = const HistoryExportQueryModel()});
}
