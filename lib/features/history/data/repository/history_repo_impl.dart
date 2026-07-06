import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'history_repo.dart';

class HistoryRepoImpl implements HistoryRepo {
  final ApiClient apiClient;

  const HistoryRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getOrderHistory(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerOrdersHistory, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getPerformance(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerOrdersPerformance, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getRevenueAnalytics(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerOrdersRevenueAnalytics, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getRatingsAnalytics() async {
    return apiClient.get(Endpoints.providerOrdersRatingsAnalytics);
  }

  @override
  Future<ApiResult<Response>> getRecentOrders(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerOrdersRecent, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> exportOrders(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerOrdersExport, queryParams: queryParams);
  }
}
