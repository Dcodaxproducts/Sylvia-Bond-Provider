import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo.dart';
import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo_impl.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service_impl.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrdersRepo>(() => OrdersRepoImpl(apiClient: Get.find()));
    Get.lazyPut<OrdersService>(() => OrdersServiceImpl(ordersRepo: Get.find()));
    Get.lazyPut<OrdersController>(() => OrdersController(ordersService: Get.find()));
  }
}
