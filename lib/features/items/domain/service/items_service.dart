import '../../data/model/models.dart';

abstract class ItemsService {
  Future<InventoryListModel> getItems({InventoryQueryModel query = const InventoryQueryModel()});

  Future<InventoryStatsModel> getStats();

  Future<List<ItemCategoryModel>> getGiftCategories();

  Future<List<InventoryItemModel>> getLookupItems();

  Future<InventoryItemModel?> createItem(CreateItemRequestModel request);

  Future<InventoryItemModel?> getItemDetails(String id);

  Future<InventoryItemModel?> updateItem({required String id, required UpdateItemRequestModel request});

  Future<InventoryItemModel?> updateAvailability({required String id, required bool isActive});

  Future<bool> deleteItem(String id);
}
