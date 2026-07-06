import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/categories/data/model/models.dart';
import 'package:sylvia_bond_provider/features/categories/data/repository/category_repo.dart';
import 'package:sylvia_bond_provider/features/categories/data/repository/category_repo_impl.dart';
import 'package:sylvia_bond_provider/features/categories/domain/service/category_service_impl.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';

void main() {
  group('category API integration', () {
    test('repo calls provider business category lookup with query params only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient(
        getResult: Success<Response>(Response('{"success":true,"data":[]}', 200)),
      );
      final CategoryRepo repo = CategoryRepoImpl(apiClient: apiClient);

      await repo.getBusinessCategories(<String, String>{'limit': '20', 'isActive': 'true'});

      expect(apiClient.lastGetUrl, Endpoints.providerBusinessCategoriesLookup);
      expect(apiClient.lastQueryParams, <String, String>{'limit': '20', 'isActive': 'true'});
    });

    test('service parses provider business category lookup response', () async {
      final _RecordingCategoryRepo categoryRepo = _RecordingCategoryRepo(
        result: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'category-1',
                  'name': 'Gift Supplier',
                  'slug': 'gift-supplier',
                  'description': null,
                  'iconKey': 'gift',
                  'sortOrder': 0,
                  'isActive': true,
                },
              ],
              'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1},
            }),
            200,
          ),
        ),
      );
      final CategoryServiceImpl service = CategoryServiceImpl(categoryRepo: categoryRepo);

      final List<BusinessCategoryModel> categories = await service.getBusinessCategories(
        query: const BusinessCategoryQueryModel(limit: 20, isActive: true),
      );

      expect(categoryRepo.queries.single, <String, String>{'limit': '20', 'isActive': 'true'});
      expect(categories.single.id, 'category-1');
      expect(categories.single.name, 'Gift Supplier');
      expect(categories.single.slug, 'gift-supplier');
      expect(categories.single.isActive, isTrue);
    });

    test('controller owns signup category state and selected category id', () async {
      final _RecordingCategoryRepo categoryRepo = _RecordingCategoryRepo(
        result: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{'id': 'category-1', 'name': 'Gift Supplier'},
                <String, dynamic>{'id': 'category-2', 'name': 'Florist'},
              ],
            }),
            200,
          ),
        ),
      );
      final CategoryController controller = CategoryController(
        categoryService: CategoryServiceImpl(categoryRepo: categoryRepo),
      );

      await controller.loadBusinessCategories();
      controller.selectBusinessCategory(controller.businessCategories.last);

      expect(controller.businessCategories.length, 2);
      expect(controller.selectedBusinessCategory?.id, 'category-2');
      expect(controller.selectedBusinessCategoryId, 'category-2');
    });
  });
}

class _RecordingApiClient implements ApiClient {
  final ApiResult<Response> getResult;

  String? lastGetUrl;
  Map<String, String>? lastQueryParams;

  _RecordingApiClient({required this.getResult});

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    lastGetUrl = uri;
    lastQueryParams = queryParams;
    return getResult;
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _RecordingCategoryRepo implements CategoryRepo {
  final ApiResult<Response> result;

  final List<Map<String, String>> queries = <Map<String, String>>[];

  _RecordingCategoryRepo({required this.result});

  @override
  Future<ApiResult<Response>> getBusinessCategories(Map<String, String> queryParams) async {
    queries.add(queryParams);
    return result;
  }
}
