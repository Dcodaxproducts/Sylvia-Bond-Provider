import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/features/items/presentation/mixin/item_categories_mixin.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsController extends GetxController with ItemCategoriesMixin implements GetxService {
  static ItemsController get find => Get.find<ItemsController>();
  static const List<String> filters = <String>['all_items', 'in_stock', 'active', 'out_of_stock', 'draft'];

  @override
  final ItemsService itemsService;

  ItemsController({required this.itemsService});

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _selectedFilterKey = filters.first;
  String get selectedFilterKey => _selectedFilterKey;

  List<InventoryItemModel> _items = const <InventoryItemModel>[];
  List<InventoryItemModel> get items => _items;

  List<InventoryItemModel> _lookupItems = <InventoryItemModel>[];
  List<InventoryItemModel> get lookupItems => _lookupItems;

  InventoryItemModel? _selectedItem;
  InventoryItemModel? get selectedItem => _selectedItem;

  List<InventoryItemModel> get filteredItems =>
      _filteredItems(items: _items, searchQuery: _searchQuery, filterKey: _selectedFilterKey);

  InventoryStatsModel _stats = const InventoryStatsModel(totalItems: 0, activeItems: 0, inactiveItems: 0);
  InventoryStatsModel get stats => _stats;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingItemDetails = false;
  bool get isLoadingItemDetails => _isLoadingItemDetails;

  bool _isLoadingLookupItems = false;
  bool get isLoadingLookupItems => _isLoadingLookupItems;

  bool _isSavingItem = false;
  bool get isSavingItem => _isSavingItem;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  @override
  void onInit() {
    super.onInit();
    loadItems();
    loadStats();
  }

  Future<void> loadItems() async {
    _isLoading = true;
    update();
    try {
      final InventoryListModel inventory = await itemsService.getItems();
      _items = inventory.items;
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  Future<void> loadStats() async {
    _stats = await itemsService.getStats();
    update();
  }

  Future<void> loadLookupItems() async {
    _isLoadingLookupItems = true;
    update();
    try {
      _lookupItems = await itemsService.getLookupItems();
    } finally {
      _isLoadingLookupItems = false;
      update();
    }
  }

  Future<InventoryItemModel?> loadItemDetails(String id) async {
    _isLoadingItemDetails = true;
    update();
    _selectedItem = await itemsService.getItemDetails(id);
    if (_selectedItem?.categoryId.isNotEmpty ?? false) {
      selectGiftCategoryById(_selectedItem!.categoryId, notify: false);
    }
    _isLoadingItemDetails = false;
    update();
    return _selectedItem;
  }

  void updateSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }

    _searchQuery = value;
    update();
  }

  void selectFilter(String filterKey) {
    if (_selectedFilterKey == filterKey) {
      return;
    }

    _selectedFilterKey = filterKey;
    update();
  }

  void resetInventoryFilters() {
    _searchQuery = '';
    _selectedFilterKey = filters.first;
    update();
  }

  Future<bool> deleteItem(String id) async {
    final bool deleted = await itemsService.deleteItem(id);
    if (!deleted) return false;

    _items = _items.where((InventoryItemModel item) => item.id != id).toList(growable: false);
    _lookupItems = _lookupItems.where((InventoryItemModel item) => item.id != id).toList(growable: false);
    if (_selectedItem?.id == id) _selectedItem = null;
    update();
    return true;
  }

  Future<bool> createItem({required CreateItemRequestModel request}) async {
    _isSavingItem = true;
    update();
    final InventoryItemModel? createdItem = await itemsService.createItem(request);
    _isSavingItem = false;
    if (createdItem == null) {
      update();
      return false;
    }

    _items = <InventoryItemModel>[createdItem, ..._items];
    _lookupItems = <InventoryItemModel>[createdItem, ..._lookupItems];
    _selectedItem = createdItem;
    clearSelectedGiftCategory(notify: false);
    update();
    return true;
  }

  Future<bool> updateItem({required String id, required UpdateItemRequestModel request}) async {
    _isSavingItem = true;
    update();
    final InventoryItemModel? updatedItem = await itemsService.updateItem(id: id, request: request);
    _isSavingItem = false;
    if (updatedItem == null) {
      update();
      return false;
    }

    _replaceItem(updatedItem);
    _selectedItem = updatedItem;
    update();
    return true;
  }

  Future<void> updateItemAvailability(String id, bool isActive) async {
    final ItemAvailability nextAvailability = isActive ? ItemAvailability.active : ItemAvailability.inactive;
    _items = _items
        .map((InventoryItemModel item) {
          if (item.id != id) return item;
          return item.copyWith(availability: nextAvailability);
        })
        .toList(growable: false);
    update();

    final InventoryItemModel? updatedItem = await itemsService.updateAvailability(id: id, isActive: isActive);
    if (updatedItem == null) return;

    _items = _items
        .map((InventoryItemModel item) {
          if (item.id != id) return item;
          return item.copyWith(availability: updatedItem.availability);
        })
        .toList(growable: false);
    update();
  }

  void _replaceItem(InventoryItemModel updatedItem) {
    _items = _items
        .map((InventoryItemModel item) => item.id == updatedItem.id ? updatedItem : item)
        .toList(growable: false);
    _lookupItems = _lookupItems
        .map((InventoryItemModel item) => item.id == updatedItem.id ? updatedItem : item)
        .toList(growable: false);
  }

  List<InventoryItemModel> _filteredItems({
    required List<InventoryItemModel> items,
    required String searchQuery,
    required String filterKey,
  }) {
    final String normalizedQuery = searchQuery.trim().toLowerCase();

    return items
        .where((InventoryItemModel item) {
          final bool matchesSearch =
              normalizedQuery.isEmpty ||
              item.titleKey.toLowerCase().contains(normalizedQuery) ||
              item.stockKey.toLowerCase().contains(normalizedQuery) ||
              item.price.toLowerCase().contains(normalizedQuery);
          final bool matchesFilter = switch (filterKey) {
            'all_items' => true,
            'in_stock' => item.stockKey != 'out_of_stock',
            'active' => item.availability.isActive,
            'out_of_stock' => item.stockKey == 'out_of_stock',
            'draft' => item.availability == ItemAvailability.pending,
            _ => true,
          };

          return matchesSearch && matchesFilter;
        })
        .toList(growable: false);
  }
}
