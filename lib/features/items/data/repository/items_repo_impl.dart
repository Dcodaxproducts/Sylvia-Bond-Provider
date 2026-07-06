import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'items_repo.dart';

class ItemsRepoImpl implements ItemsRepo {
  final ApiClient apiClient;

  const ItemsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getInventory(Map<String, String> queryParams) async {
    return await apiClient.get(Endpoints.providerInventory, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getGiftCategories(Map<String, String> queryParams) async {
    return await apiClient.get(Endpoints.giftCategoriesLookup, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getStats() async => await apiClient.get(Endpoints.providerInventoryStats);

  @override
  Future<ApiResult<Response>> getInventoryLookup() async =>
      await apiClient.get(Endpoints.providerInventoryLookup);

  @override
  Future<ApiResult<Response>> createInventoryItem(Map<String, dynamic> body) async {
    return await apiClient.post(Endpoints.providerInventory, body);
  }

  @override
  Future<ApiResult<Response>> getInventoryItem(String id) async =>
      await apiClient.get('${Endpoints.providerInventory}/$id');

  @override
  Future<ApiResult<Response>> updateInventoryItem(String id, Map<String, dynamic> body) async {
    return await apiClient.patch('${Endpoints.providerInventory}/$id', body);
  }

  @override
  Future<ApiResult<Response>> deleteInventoryItem(String id) async {
    return await apiClient.delete('${Endpoints.providerInventory}/$id');
  }
}
