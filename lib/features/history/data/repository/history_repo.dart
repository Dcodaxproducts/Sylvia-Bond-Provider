import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class HistoryRepo {
  Future<ApiResult<Response>> getOrderHistory(Map<String, String> queryParams);

  Future<ApiResult<Response>> getPerformance(Map<String, String> queryParams);

  Future<ApiResult<Response>> getRevenueAnalytics(Map<String, String> queryParams);

  Future<ApiResult<Response>> getRatingsAnalytics();

  Future<ApiResult<Response>> getRecentOrders(Map<String, String> queryParams);

  Future<ApiResult<Response>> exportOrders(Map<String, String> queryParams);
}
