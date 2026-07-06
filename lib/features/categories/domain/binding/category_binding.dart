import 'package:sylvia_bond_provider/imports.dart';

import '../../data/repository/category_repo.dart';
import '../../data/repository/category_repo_impl.dart';
import '../../presentation/controller/category_controller.dart';
import '../service/category_service.dart';
import '../service/category_service_impl.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryRepo>(() => CategoryRepoImpl(apiClient: Get.find()));
    Get.lazyPut<CategoryService>(() => CategoryServiceImpl(categoryRepo: Get.find()));
    Get.lazyPut<CategoryController>(() => CategoryController(categoryService: Get.find()));
  }
}
