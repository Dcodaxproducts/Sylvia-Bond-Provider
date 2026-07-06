import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin ItemCategoriesMixin on GetxController {
  ItemsService get itemsService;

  List<ItemCategoryModel> _giftCategories = const <ItemCategoryModel>[];
  List<ItemCategoryModel> get giftCategories => _giftCategories;

  ItemCategoryModel? _selectedGiftCategory;
  ItemCategoryModel? get selectedGiftCategory => _selectedGiftCategory;

  String get selectedGiftCategoryId => _selectedGiftCategory?.id ?? '';

  bool _isLoadingGiftCategories = false;
  bool get isLoadingGiftCategories => _isLoadingGiftCategories;

  Future<void> loadGiftCategories() async {
    if (_isLoadingGiftCategories) return;

    _isLoadingGiftCategories = true;
    update();
    _giftCategories = await itemsService.getGiftCategories();
    if (_selectedGiftCategory != null) {
      selectGiftCategoryById(_selectedGiftCategory!.id, notify: false);
    }
    _isLoadingGiftCategories = false;
    update();
  }

  void selectGiftCategory(ItemCategoryModel category) {
    _selectedGiftCategory = category;
    update();
  }

  void selectGiftCategoryById(String categoryId, {bool notify = true}) {
    final String normalizedId = categoryId.trim();
    if (normalizedId.isEmpty) {
      _selectedGiftCategory = null;
      if (notify) update();
      return;
    }

    _selectedGiftCategory = _giftCategories.firstWhereOrNull(
      (ItemCategoryModel category) => category.id == normalizedId,
    );
    if (notify) update();
  }

  void clearSelectedGiftCategory({bool notify = true}) {
    _selectedGiftCategory = null;
    if (notify) update();
  }
}
