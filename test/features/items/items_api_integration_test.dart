import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/data/repository/items_repo.dart';
import 'package:sylvia_bond_provider/features/items/data/repository/items_repo_impl.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service_impl.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('items inventory API integration', () {
    test('repo calls provider inventory endpoints with primitive maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final ItemsRepo repo = ItemsRepoImpl(apiClient: apiClient);

      await repo.getInventory(<String, String>{'limit': '20', 'status': 'ACTIVE'});
      await repo.getGiftCategories(<String, String>{'lookup': 'true'});
      await repo.getStats();
      await repo.getInventoryLookup();
      await repo.getInventoryItem('gift-1');
      await repo.createInventoryItem(<String, dynamic>{
        'name': 'Luxury Perfume',
        'price': 99.99,
        'categoryId': 'cat-1',
        'imageUrls': <String>['https://cdn.example.com/perfume.png'],
      });
      await repo.updateInventoryItem('gift-1', <String, dynamic>{
        'status': 'INACTIVE',
        'isAvailable': false,
        'reason': 'Item paused by provider.',
      });
      await repo.deleteInventoryItem('gift-1');

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerInventory, <String, String>{'limit': '20', 'status': 'ACTIVE'}),
        const _GetRequest(Endpoints.giftCategories, <String, String>{'lookup': 'true'}),
        const _GetRequest(Endpoints.providerInventoryStats, null),
        const _GetRequest(Endpoints.providerInventoryLookup, null),
        const _GetRequest('${Endpoints.providerInventory}/gift-1', null),
      ]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.providerInventory, <String, dynamic>{
          'name': 'Luxury Perfume',
          'price': 99.99,
          'categoryId': 'cat-1',
          'imageUrls': <String>['https://cdn.example.com/perfume.png'],
        }),
      ]);
      expect(apiClient.patchRequests, <_PatchRequest>[
        const _PatchRequest('${Endpoints.providerInventory}/gift-1', <String, dynamic>{
          'status': 'INACTIVE',
          'isAvailable': false,
          'reason': 'Item paused by provider.',
        }),
      ]);
      expect(apiClient.deleteRequests, <String>['${Endpoints.providerInventory}/gift-1']);
    });

    test('request models serialize provider inventory DTOs without unsupported stock fields', () {
      const CreateItemRequestModel createRequest = CreateItemRequestModel(
        name: 'Luxury Perfume',
        description: 'Long-lasting premium fragrance.',
        shortDescription: 'Premium fragrance gift.',
        price: 99.99,
        categoryId: 'cat-1',
        imageUrls: <String>['https://cdn.example.com/perfume.png'],
        variants: <Map<String, dynamic>>[
          <String, dynamic>{'name': '50ml', 'price': 129.99, 'isDefault': true},
        ],
      );
      const UpdateItemRequestModel updateRequest = UpdateItemRequestModel(
        name: 'Luxury Perfume Updated',
        price: 119.99,
        categoryId: 'cat-1',
        imageUrls: <String>['https://cdn.example.com/perfume-updated.png'],
        status: ItemAvailability.inactive,
        isAvailable: false,
        reason: 'Temporarily paused.',
        replaceVariants: true,
      );

      expect(createRequest.toJson(), <String, dynamic>{
        'name': 'Luxury Perfume',
        'description': 'Long-lasting premium fragrance.',
        'shortDescription': 'Premium fragrance gift.',
        'price': 99.99,
        'categoryId': 'cat-1',
        'imageUrls': <String>['https://cdn.example.com/perfume.png'],
        'variants': <Map<String, dynamic>>[
          <String, dynamic>{'name': '50ml', 'price': 129.99, 'isDefault': true},
        ],
      });
      expect(createRequest.toJson(), isNot(containsPair('stock', anything)));
      expect(createRequest.toJson(), isNot(containsPair('stockLimit', anything)));
      expect(updateRequest.toJson(), <String, dynamic>{
        'name': 'Luxury Perfume Updated',
        'price': 119.99,
        'categoryId': 'cat-1',
        'imageUrls': <String>['https://cdn.example.com/perfume-updated.png'],
        'status': 'INACTIVE',
        'isAvailable': false,
        'reason': 'Temporarily paused.',
        'replaceVariants': true,
      });
    });

    test('service parses inventory list, stats, and availability update envelopes', () async {
      final _StubItemsRepo repo = _StubItemsRepo(
        inventoryResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'gift-1',
                  'name': 'Luxury Perfume',
                  'price': 99.99,
                  'currency': 'PKR',
                  'status': 'ACTIVE',
                  'isAvailable': true,
                  'category': <String, dynamic>{'id': 'cat-1', 'name': 'Perfumes'},
                  'imageUrls': <String>['https://cdn.example.com/perfume.png'],
                },
              ],
              'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
              'message': 'Provider inventory fetched successfully',
            }),
            200,
          ),
        ),
        statsResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'totalItems': 1,
                'activeItems': 1,
                'inactiveItems': 0,
                'pendingApprovalItems': 0,
                'rejectedItems': 0,
              },
            }),
            200,
          ),
        ),
        updateResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 'gift-1',
                'name': 'Luxury Perfume',
                'price': 99.99,
                'currency': 'PKR',
                'status': 'INACTIVE',
                'isAvailable': false,
              },
            }),
            200,
          ),
        ),
      );
      final ItemsService service = ItemsServiceImpl(itemsRepo: repo);

      final InventoryListModel inventory = await service.getItems(
        query: const InventoryQueryModel(limit: 20, status: 'ACTIVE'),
      );
      final InventoryStatsModel stats = await service.getStats();
      final InventoryItemModel? updatedItem = await service.updateAvailability(id: 'gift-1', isActive: false);

      expect(repo.inventoryQueries, <Map<String, String>>[
        <String, String>{'limit': '20', 'status': 'ACTIVE'},
      ]);
      expect(inventory.items.single.id, 'gift-1');
      expect(inventory.items.single.titleKey, 'Luxury Perfume');
      expect(inventory.items.single.price, 'PKR 99.99');
      expect(inventory.items.single.stockKey, 'Perfumes');
      expect(inventory.items.single.imageUrl, 'https://cdn.example.com/perfume.png');
      expect(inventory.items.single.availability, ItemAvailability.active);
      expect(inventory.total, 1);
      expect(stats.totalItems, 1);
      expect(stats.activeItems, 1);
      expect(updatedItem?.availability, ItemAvailability.inactive);
      expect(repo.updateBodies, <Map<String, dynamic>>[
        <String, dynamic>{'status': 'INACTIVE', 'isAvailable': false, 'reason': 'Item paused by provider.'},
      ]);
    });

    test('service parses lookup/detail and delete result envelopes', () async {
      final _StubItemsRepo repo = _StubItemsRepo(
        inventoryResult: Success<Response>(Response('{"success":true,"data":[]}', 200)),
        statsResult: Success<Response>(Response('{"success":true,"data":{}}', 200)),
        updateResult: Success<Response>(Response('{"success":true,"data":{}}', 200)),
        lookupResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'gift-1',
                  'name': 'Luxury Perfume',
                  'price': 99.99,
                  'currency': 'PKR',
                  'status': 'ACTIVE',
                  'isAvailable': true,
                  'imageUrls': <String>['https://cdn.example.com/perfume.png'],
                },
              ],
            }),
            200,
          ),
        ),
        detailResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 'gift-1',
                'name': 'Luxury Perfume',
                'description': 'Long-lasting premium fragrance.',
                'price': 99.99,
                'currency': 'PKR',
                'status': 'ACTIVE',
                'isAvailable': true,
                'variants': <Map<String, dynamic>>[
                  <String, dynamic>{'id': 'variant-1', 'name': '50ml', 'price': 129.99, 'isDefault': true},
                ],
              },
            }),
            200,
          ),
        ),
        deleteResult: Success<Response>(Response('{"success":true,"message":"Inventory item deleted"}', 200)),
      );
      final ItemsService service = ItemsServiceImpl(itemsRepo: repo);

      final List<InventoryItemModel> lookupItems = await service.getLookupItems();
      final InventoryItemModel? detail = await service.getItemDetails('gift-1');
      final bool deleted = await service.deleteItem('gift-1');

      expect(lookupItems.single.id, 'gift-1');
      expect(lookupItems.single.titleKey, 'Luxury Perfume');
      expect(detail?.id, 'gift-1');
      expect(detail?.price, 'PKR 99.99');
      expect(deleted, isTrue);
      expect(repo.detailIds, <String>['gift-1']);
      expect(repo.deleteIds, <String>['gift-1']);
    });

    test('service parses gift categories and serializes create/update item requests', () async {
      final _StubItemsRepo repo = _StubItemsRepo(
        inventoryResult: Success<Response>(Response('{"success":true,"data":[]}', 200)),
        statsResult: Success<Response>(Response('{"success":true,"data":{}}', 200)),
        updateResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 'gift-1',
                'name': 'Luxury Perfume Updated',
                'price': 119.99,
                'currency': 'USD',
                'categoryId': 'cat-1',
                'category': <String, dynamic>{'id': 'cat-1', 'name': 'Perfumes'},
                'status': 'INACTIVE',
                'isAvailable': false,
                'imageUrls': <String>['https://cdn.example.com/perfume-updated.png'],
              },
            }),
            200,
          ),
        ),
        categoryResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'cat-1',
                  'name': 'Perfumes',
                  'imageUrl': 'https://cdn.example.com/cat.png',
                },
              ],
            }),
            200,
          ),
        ),
        createResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 'gift-created',
                'name': 'Luxury Perfume',
                'price': 99.99,
                'currency': 'USD',
                'categoryId': 'cat-1',
                'category': <String, dynamic>{'id': 'cat-1', 'name': 'Perfumes'},
                'status': 'ACTIVE',
                'isAvailable': true,
                'imageUrls': <String>['https://cdn.example.com/perfume.png'],
              },
            }),
            201,
          ),
        ),
      );
      final ItemsService service = ItemsServiceImpl(itemsRepo: repo);

      final List<ItemCategoryModel> categories = await service.getGiftCategories();
      final InventoryItemModel? created = await service.createItem(
        const CreateItemRequestModel(
          name: 'Luxury Perfume',
          price: 99.99,
          categoryId: 'cat-1',
          imageUrls: <String>['https://cdn.example.com/perfume.png'],
        ),
      );
      final InventoryItemModel? updated = await service.updateItem(
        id: 'gift-1',
        request: const UpdateItemRequestModel(
          name: 'Luxury Perfume Updated',
          price: 119.99,
          categoryId: 'cat-1',
          imageUrls: <String>['https://cdn.example.com/perfume-updated.png'],
          status: ItemAvailability.inactive,
          isAvailable: false,
          reason: 'Temporarily paused.',
        ),
      );

      expect(repo.categoryQueries.single, <String, String>{'lookup': 'true'});
      expect(categories.single.id, 'cat-1');
      expect(categories.single.name, 'Perfumes');
      expect(repo.createBodies.single, <String, dynamic>{
        'name': 'Luxury Perfume',
        'price': 99.99,
        'categoryId': 'cat-1',
        'imageUrls': <String>['https://cdn.example.com/perfume.png'],
      });
      expect(repo.updateBodies.last, <String, dynamic>{
        'name': 'Luxury Perfume Updated',
        'price': 119.99,
        'categoryId': 'cat-1',
        'imageUrls': <String>['https://cdn.example.com/perfume-updated.png'],
        'status': 'INACTIVE',
        'isAvailable': false,
        'reason': 'Temporarily paused.',
      });
      expect(created?.id, 'gift-created');
      expect(created?.categoryId, 'cat-1');
      expect(updated?.availability, ItemAvailability.inactive);
      expect(updated?.imageUrls, <String>['https://cdn.example.com/perfume-updated.png']);
    });

    test('controller loads inventory and patches availability without raw API handling', () async {
      final _FakeItemsService service = _FakeItemsService();
      final ItemsController controller = ItemsController(itemsService: service);

      expect(controller.items, isEmpty);
      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadItems();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;
      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      await controller.loadStats();
      expect(controller.items.map((InventoryItemModel item) => item.id), <String>['gift-1']);
      expect(controller.stats.totalItems, 1);

      await controller.updateItemAvailability('gift-1', false);
      expect(service.updatedAvailability, <String, bool>{'gift-1': false});
      expect(controller.items.single.availability, ItemAvailability.inactive);

      await controller.loadLookupItems();
      expect(controller.lookupItems.map((InventoryItemModel item) => item.id), <String>['gift-1']);
      final InventoryItemModel? detail = await controller.loadItemDetails('gift-1');
      expect(detail?.id, 'gift-1');
      expect(controller.selectedItem?.id, 'gift-1');
      final bool deleted = await controller.deleteItem('gift-1');
      expect(deleted, isTrue);
      expect(service.deletedIds, <String>['gift-1']);
      expect(controller.items, isEmpty);
    });

    test('controller owns item create/edit category state and delegates to service', () async {
      final _FakeItemsService service = _FakeItemsService();
      final ItemsController controller = ItemsController(itemsService: service);

      await controller.loadGiftCategories();
      expect(controller.giftCategories.single.id, 'cat-1');
      expect(controller.selectedGiftCategoryId, isEmpty);

      controller.selectGiftCategory(controller.giftCategories.single);
      expect(controller.selectedGiftCategoryId, 'cat-1');

      final bool created = await controller.createItem(
        request: CreateItemRequestModel(
          name: 'Luxury Perfume',
          price: 99.99,
          categoryId: controller.selectedGiftCategoryId,
          imageUrls: const <String>['https://cdn.example.com/perfume.png'],
        ),
      );
      final bool updated = await controller.updateItem(
        id: 'gift-created',
        request: const UpdateItemRequestModel(name: 'Luxury Perfume Updated', price: 119.99),
      );

      expect(created, isTrue);
      expect(updated, isTrue);
      expect(service.createdRequests.single.categoryId, 'cat-1');
      expect(service.updatedRequests.single.name, 'Luxury Perfume Updated');
      expect(controller.items.map((InventoryItemModel item) => item.id), contains('gift-created'));
      expect(
        controller.items.firstWhere((InventoryItemModel item) => item.id == 'gift-created').titleKey,
        'Luxury Perfume Updated',
      );
    });
  });
}

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_PatchRequest> patchRequests = <_PatchRequest>[];
  final List<String> deleteRequests = <String>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    deleteRequests.add(url);
    return Success<Response>(Response('{"success":true}', 200));
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    return Success<Response>(Response('{"success":true,"data":[]}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_PatchRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubItemsRepo implements ItemsRepo {
  final ApiResult<Response> inventoryResult;
  final ApiResult<Response> statsResult;
  final ApiResult<Response> updateResult;
  final ApiResult<Response> categoryResult;
  final ApiResult<Response> createResult;
  final ApiResult<Response> lookupResult;
  final ApiResult<Response> detailResult;
  final ApiResult<Response> deleteResult;
  final List<Map<String, String>> inventoryQueries = <Map<String, String>>[];
  final List<Map<String, String>> categoryQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> createBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> updateBodies = <Map<String, dynamic>>[];
  final List<String> detailIds = <String>[];
  final List<String> deleteIds = <String>[];

  _StubItemsRepo({
    required this.inventoryResult,
    required this.statsResult,
    required this.updateResult,
    ApiResult<Response>? categoryResult,
    ApiResult<Response>? createResult,
    ApiResult<Response>? lookupResult,
    ApiResult<Response>? detailResult,
    ApiResult<Response>? deleteResult,
  }) : categoryResult = categoryResult ?? Success<Response>(Response('{"success":true,"data":[]}', 200)),
       createResult = createResult ?? Success<Response>(Response('{"success":true,"data":{}}', 200)),
       lookupResult = lookupResult ?? Success<Response>(Response('{"success":true,"data":[]}', 200)),
       detailResult = detailResult ?? Success<Response>(Response('{"success":true,"data":null}', 200)),
       deleteResult = deleteResult ?? Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> getInventory(Map<String, String> queryParams) async {
    inventoryQueries.add(queryParams);
    return inventoryResult;
  }

  @override
  Future<ApiResult<Response>> getStats() async => statsResult;

  @override
  Future<ApiResult<Response>> getGiftCategories(Map<String, String> queryParams) async {
    categoryQueries.add(queryParams);
    return categoryResult;
  }

  @override
  Future<ApiResult<Response>> getInventoryLookup() async => lookupResult;

  @override
  Future<ApiResult<Response>> createInventoryItem(Map<String, dynamic> body) async {
    createBodies.add(body);
    return createResult;
  }

  @override
  Future<ApiResult<Response>> getInventoryItem(String id) async {
    detailIds.add(id);
    return detailResult;
  }

  @override
  Future<ApiResult<Response>> updateInventoryItem(String id, Map<String, dynamic> body) async {
    updateBodies.add(body);
    return updateResult;
  }

  @override
  Future<ApiResult<Response>> deleteInventoryItem(String id) async {
    deleteIds.add(id);
    return deleteResult;
  }
}

class _FakeItemsService implements ItemsService {
  final Map<String, bool> updatedAvailability = <String, bool>{};
  final List<String> deletedIds = <String>[];
  final List<CreateItemRequestModel> createdRequests = <CreateItemRequestModel>[];
  final List<UpdateItemRequestModel> updatedRequests = <UpdateItemRequestModel>[];

  @override
  Future<InventoryListModel> getItems({InventoryQueryModel query = const InventoryQueryModel()}) async {
    return InventoryListModel(
      items: <InventoryItemModel>[
        ItemsData.items.first.copyWith(id: 'gift-1', availability: ItemAvailability.active),
      ],
      total: 1,
      page: 1,
      limit: 10,
      totalPages: 1,
    );
  }

  @override
  Future<InventoryStatsModel> getStats() async => const InventoryStatsModel(totalItems: 1, activeItems: 1);

  @override
  Future<List<ItemCategoryModel>> getGiftCategories() async {
    return const <ItemCategoryModel>[ItemCategoryModel(id: 'cat-1', name: 'Perfumes')];
  }

  @override
  Future<List<InventoryItemModel>> getLookupItems() async {
    return <InventoryItemModel>[ItemsData.items.first.copyWith(id: 'gift-1')];
  }

  @override
  Future<InventoryItemModel?> createItem(CreateItemRequestModel request) async {
    createdRequests.add(request);
    return ItemsData.items.first.copyWith(
      id: 'gift-created',
      titleKey: request.name,
      price: '\$${request.price.toStringAsFixed(2)}',
      stockKey: 'Perfumes',
      categoryId: request.categoryId,
      categoryName: 'Perfumes',
      imageUrls: request.imageUrls,
      imageUrl: request.imageUrls.isEmpty ? null : request.imageUrls.first,
    );
  }

  @override
  Future<InventoryItemModel?> updateItem({
    required String id,
    required UpdateItemRequestModel request,
  }) async {
    updatedRequests.add(request);
    return ItemsData.items.first.copyWith(
      id: id,
      titleKey: request.name ?? 'Luxury Perfume Updated',
      price: request.price == null ? '\$99.99' : '\$${request.price!.toStringAsFixed(2)}',
    );
  }

  @override
  Future<InventoryItemModel?> getItemDetails(String id) async {
    return ItemsData.items.first.copyWith(id: id);
  }

  @override
  Future<InventoryItemModel?> updateAvailability({required String id, required bool isActive}) async {
    updatedAvailability[id] = isActive;
    return ItemsData.items.first.copyWith(
      id: id,
      availability: isActive ? ItemAvailability.active : ItemAvailability.inactive,
    );
  }

  @override
  Future<bool> deleteItem(String id) async {
    deletedIds.add(id);
    return true;
  }
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) {
    return other is _GetRequest && other.uri == uri && _mapEquals(other.queryParams, queryParams);
  }

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => '_GetRequest(uri: $uri, queryParams: $queryParams)';
}

class _PatchRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _PatchRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return other is _PatchRequest && other.uri == uri && _mapEquals(other.body, body);
  }

  @override
  int get hashCode => Object.hash(uri, body);

  @override
  String toString() => '_PatchRequest(uri: $uri, body: $body)';
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return other is _BodyRequest && other.uri == uri && _mapEquals(other.body, body);
  }

  @override
  int get hashCode => Object.hash(uri, body);

  @override
  String toString() => '_BodyRequest(uri: $uri, body: $body)';
}

bool _mapEquals(Map<dynamic, dynamic>? left, Map<dynamic, dynamic>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null) return false;
  if (left.length != right.length) return false;
  for (final MapEntry<dynamic, dynamic> entry in left.entries) {
    if (!_valueEquals(right[entry.key], entry.value)) return false;
  }
  return true;
}

bool _valueEquals(dynamic left, dynamic right) {
  if (left is Map<dynamic, dynamic> && right is Map<dynamic, dynamic>) return _mapEquals(left, right);
  if (left is List<dynamic> && right is List<dynamic>) {
    if (left.length != right.length) return false;
    for (int index = 0; index < left.length; index += 1) {
      if (!_valueEquals(left[index], right[index])) return false;
    }
    return true;
  }
  return left == right;
}
