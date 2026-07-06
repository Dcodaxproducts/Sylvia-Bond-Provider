import 'package:sylvia_bond_provider/imports.dart';

import '../../data/model/models.dart';
import '../../domain/service/category_service.dart';

class CategoryController extends GetxController implements GetxService {
  final CategoryService categoryService;

  CategoryController({required this.categoryService});

  static CategoryController get find => Get.find<CategoryController>();

  List<BusinessCategoryModel> _businessCategories = const <BusinessCategoryModel>[];
  List<BusinessCategoryModel> get businessCategories => _businessCategories;

  BusinessCategoryModel? _selectedBusinessCategory;
  BusinessCategoryModel? get selectedBusinessCategory => _selectedBusinessCategory;

  String get selectedBusinessCategoryId => _selectedBusinessCategory?.id ?? '';

  bool _isLoadingBusinessCategories = false;
  bool get isLoadingBusinessCategories => _isLoadingBusinessCategories;

  Future<void> loadBusinessCategories() async {
    _isLoadingBusinessCategories = true;
    update();

    _businessCategories = await categoryService.getBusinessCategories();
    if (_businessCategories.isNotEmpty && _selectedBusinessCategory == null) {
      _selectedBusinessCategory = _businessCategories.first;
    }

    _isLoadingBusinessCategories = false;
    update();
  }

  void selectBusinessCategory(BusinessCategoryModel category) {
    _selectedBusinessCategory = category;
    update();
  }
}
