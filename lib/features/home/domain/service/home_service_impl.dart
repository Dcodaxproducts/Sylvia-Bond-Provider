import 'dart:convert';

import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/data/repository/home_repo.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'home_service.dart';

class HomeServiceImpl implements HomeService {
  final HomeRepo homeRepo;

  const HomeServiceImpl({required this.homeRepo});

  @override
  Future<HomeDashboardModel> getDashboard() async {
    final ApiResult<Response> result = await homeRepo.getDashboard();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic>) return HomeDashboardModel.fromJson(data);
    }
    return HomeDashboardModel.empty();
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
