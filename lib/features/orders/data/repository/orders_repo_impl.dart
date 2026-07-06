import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo.dart';

class OrdersRepoImpl implements OrdersRepo {
  final ApiClient apiClient;

  const OrdersRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getOrders(Map<String, String> queryParams) async {
    return await apiClient.get(Endpoints.providerOrders, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getSummary(Map<String, String> queryParams) async {
    return await apiClient.get(Endpoints.providerOrdersSummary, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getRejectReasons() async {
    return await apiClient.get(Endpoints.providerOrdersRejectReasons);
  }

  @override
  Future<ApiResult<Response>> getOrderDetails(String id) async {
    return await apiClient.get('${Endpoints.providerOrders}/$id');
  }

  @override
  Future<ApiResult<Response>> runOrderAction(String id, Map<String, dynamic> body) async {
    return await apiClient.post('${Endpoints.providerOrders}/$id/action', body);
  }

  @override
  Future<ApiResult<Response>> getTimeline(String id) async {
    return await apiClient.get('${Endpoints.providerOrders}/$id/timeline');
  }

  @override
  Future<ApiResult<Response>> getChecklist(String id) async {
    return await apiClient.get('${Endpoints.providerOrders}/$id/checklist');
  }

  @override
  Future<ApiResult<Response>> updateChecklist(String id, Map<String, dynamic> body) async {
    return await apiClient.patch('${Endpoints.providerOrders}/$id/checklist', body);
  }
}
