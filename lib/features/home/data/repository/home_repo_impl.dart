import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'home_repo.dart';

class HomeRepoImpl implements HomeRepo {
  final ApiClient apiClient;

  const HomeRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getDashboard() async => await apiClient.get(Endpoints.providerDashboard);
}
