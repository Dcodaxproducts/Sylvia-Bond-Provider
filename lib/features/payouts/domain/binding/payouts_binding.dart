import 'package:sylvia_bond_provider/features/payouts/data/repository/payouts_repo.dart';
import 'package:sylvia_bond_provider/features/payouts/data/repository/payouts_repo_impl.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service_impl.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PayoutsRepo>(() => PayoutsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<PayoutsService>(() => PayoutsServiceImpl(payoutsRepo: Get.find()));
    Get.lazyPut<PayoutsController>(() => PayoutsController(payoutsService: Get.find()));
  }
}
