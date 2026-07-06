import 'package:sylvia_bond_provider/features/items/data/repository/items_repo.dart';
import 'package:sylvia_bond_provider/features/items/data/repository/items_repo_impl.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service_impl.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ItemsRepo>(() => ItemsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<ItemsService>(() => ItemsServiceImpl(itemsRepo: Get.find()));
    Get.lazyPut<ItemsController>(() => ItemsController(itemsService: Get.find()));
  }
}
