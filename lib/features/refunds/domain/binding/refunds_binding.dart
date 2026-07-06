import 'package:sylvia_bond_provider/features/refunds/data/repository/refunds_repo.dart';
import 'package:sylvia_bond_provider/features/refunds/data/repository/refunds_repo_impl.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service_impl.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RefundsRepo>(() => RefundsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<RefundsService>(() => RefundsServiceImpl(refundsRepo: Get.find()));
    Get.lazyPut<RefundsController>(() => RefundsController(refundsService: Get.find()));
  }
}
