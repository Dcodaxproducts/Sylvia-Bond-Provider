import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class CategoryRepo {
  Future<ApiResult<Response>> getBusinessCategories(Map<String, String> queryParams);
}
