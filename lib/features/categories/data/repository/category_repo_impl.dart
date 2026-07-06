import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'category_repo.dart';

class CategoryRepoImpl implements CategoryRepo {
  final ApiClient apiClient;

  const CategoryRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getBusinessCategories(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerBusinessCategoriesLookup, queryParams: queryParams);
}
