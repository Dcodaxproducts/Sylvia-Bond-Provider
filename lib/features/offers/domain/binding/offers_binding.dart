import 'package:sylvia_bond_provider/features/offers/data/repository/offers_repo.dart';
import 'package:sylvia_bond_provider/features/offers/data/repository/offers_repo_impl.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service_impl.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OffersRepo>(() => OffersRepoImpl(apiClient: Get.find()));
    Get.lazyPut<OffersService>(() => OffersServiceImpl(offersRepo: Get.find()));
    Get.lazyPut<OffersController>(() => OffersController(offersService: Get.find()));
  }
}
