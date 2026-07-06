import 'package:sylvia_bond_provider/features/home/data/repository/home_repo.dart';
import 'package:sylvia_bond_provider/features/home/data/repository/home_repo_impl.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service_impl.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeRepo>(() => HomeRepoImpl(apiClient: Get.find()));
    Get.lazyPut<HomeService>(() => HomeServiceImpl(homeRepo: Get.find()));
    Get.lazyPut<HomeController>(() => HomeController(homeService: Get.find()));
  }
}
