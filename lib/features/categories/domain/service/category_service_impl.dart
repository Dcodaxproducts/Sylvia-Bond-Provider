import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

import '../../data/model/models.dart';
import '../../data/repository/category_repo.dart';
import 'category_service.dart';

class CategoryServiceImpl implements CategoryService {
  final CategoryRepo categoryRepo;

  const CategoryServiceImpl({required this.categoryRepo});

  @override
  Future<List<BusinessCategoryModel>> getBusinessCategories({
    BusinessCategoryQueryModel query = const BusinessCategoryQueryModel(limit: 20, isActive: true),
  }) async {
    final ApiResult<Response> result = await categoryRepo.getBusinessCategories(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      return _listFromResponse(response.body)
          .map((Map<String, dynamic> item) => BusinessCategoryModel.fromJson(item))
          .where((BusinessCategoryModel item) => item.id.isNotEmpty)
          .toList();
    }
    return const <BusinessCategoryModel>[];
  }

  List<Map<String, dynamic>> _listFromResponse(String body) {
    final Map<String, dynamic>? json = _decodeResponse(body);
    final dynamic data = json?['data'];
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      final dynamic items = data['items'] ?? data['categories'] ?? data['results'];
      if (items is List) return items.whereType<Map<String, dynamic>>().toList();
    }
    return const <Map<String, dynamic>>[];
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
