import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

abstract class HomeRepo {
  Future<ApiResult<Response>> getDashboard();
}
