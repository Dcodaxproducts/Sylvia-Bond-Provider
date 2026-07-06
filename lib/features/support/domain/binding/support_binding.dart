import 'package:sylvia_bond_provider/features/support/data/repository/support_repo.dart';
import 'package:sylvia_bond_provider/features/support/data/repository/support_repo_impl.dart';
import 'package:sylvia_bond_provider/features/support/domain/service/support_service.dart';
import 'package:sylvia_bond_provider/features/support/domain/service/support_service_impl.dart';
import 'package:sylvia_bond_provider/features/support/presentation/controller/support_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SupportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportRepo>(() => const SupportRepoImpl());
    Get.lazyPut<SupportService>(() => SupportServiceImpl(supportRepo: Get.find()));
    Get.lazyPut<SupportController>(() => SupportController(supportService: Get.find()));
  }
}
