import 'dart:convert';

import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import '../../data/model/models.dart';
import '../../data/repository/items_repo.dart';
import 'items_service.dart';

class ItemsServiceImpl implements ItemsService {
  final ItemsRepo itemsRepo;

  const ItemsServiceImpl({required this.itemsRepo});

  @override
  Future<InventoryListModel> getItems({InventoryQueryModel query = const InventoryQueryModel()}) async {
    final ApiResult<Response> result = await itemsRepo.getInventory(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json != null) return InventoryListModel.fromEnvelope(json);
    }
    return InventoryListModel.empty();
  }

  @override
  Future<InventoryStatsModel> getStats() async {
    final ApiResult<Response> result = await itemsRepo.getStats();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json != null) return InventoryStatsModel.fromEnvelope(json);
    }
    return const InventoryStatsModel(totalItems: 0, activeItems: 0, inactiveItems: 0);
  }

  @override
  Future<List<ItemCategoryModel>> getGiftCategories() async {
    final ApiResult<Response> result = await itemsRepo.getGiftCategories(<String, String>{'lookup': 'true'});
    if (result case Success(data: final Response response)) {
      return _listFromResponse(response.body)
          .map((Map<String, dynamic> item) => ItemCategoryModel.fromJson(item))
          .where((ItemCategoryModel category) => category.id.isNotEmpty)
          .toList(growable: false);
    }
    return const <ItemCategoryModel>[];
  }

  @override
  Future<List<InventoryItemModel>> getLookupItems() async {
    final ApiResult<Response> result = await itemsRepo.getInventoryLookup();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json != null) return InventoryListModel.fromEnvelope(json).items;
    }
    return const <InventoryItemModel>[];
  }

  @override
  Future<InventoryItemModel?> createItem(CreateItemRequestModel request) async {
    final ApiResult<Response> result = await itemsRepo.createInventoryItem(request.toJson());
    return _itemFromResult(result);
  }

  @override
  Future<InventoryItemModel?> getItemDetails(String id) async {
    final ApiResult<Response> result = await itemsRepo.getInventoryItem(id);
    return _itemFromResult(result);
  }

  @override
  Future<InventoryItemModel?> updateItem({
    required String id,
    required UpdateItemRequestModel request,
  }) async {
    final Map<String, dynamic> body = request.toJson();
    if (body.isEmpty) return null;
    final ApiResult<Response> result = await itemsRepo.updateInventoryItem(id, body);
    return _itemFromResult(result);
  }

  @override
  Future<InventoryItemModel?> updateAvailability({required String id, required bool isActive}) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'status': isActive ? 'ACTIVE' : 'INACTIVE',
      'isAvailable': isActive,
      'reason': isActive ? 'Item reactivated after stock update.' : 'Item paused by provider.',
    };
    final ApiResult<Response> result = await itemsRepo.updateInventoryItem(id, body);
    return _itemFromResult(result);
  }

  @override
  Future<bool> deleteItem(String id) async {
    final ApiResult<Response> result = await itemsRepo.deleteInventoryItem(id);
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      return json?['success'] != false;
    }
    return false;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  InventoryItemModel? _itemFromResult(ApiResult<Response> result) {
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic> && data.isNotEmpty) return InventoryItemModel.fromJson(data);
      if (data is Map && data.isNotEmpty) return InventoryItemModel.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  List<Map<String, dynamic>> _listFromResponse(String body) {
    final Map<String, dynamic>? json = _decodeResponse(body);
    final dynamic data = json?['data'];
    if (data is List<dynamic>) return data.whereType<Map<String, dynamic>>().toList(growable: false);
    if (data is Map<String, dynamic>) {
      final dynamic items = data['items'] ?? data['categories'] ?? data['results'];
      if (items is List<dynamic>) return items.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    return const <Map<String, dynamic>>[];
  }
}
