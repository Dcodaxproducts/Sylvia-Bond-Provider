import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

abstract class ItemsRepo {
  Future<ApiResult<Response>> getInventory(Map<String, String> queryParams);

  Future<ApiResult<Response>> getGiftCategories(Map<String, String> queryParams);

  Future<ApiResult<Response>> getStats();

  Future<ApiResult<Response>> getInventoryLookup();

  Future<ApiResult<Response>> createInventoryItem(Map<String, dynamic> body);

  Future<ApiResult<Response>> getInventoryItem(String id);

  Future<ApiResult<Response>> updateInventoryItem(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> deleteInventoryItem(String id);
}
