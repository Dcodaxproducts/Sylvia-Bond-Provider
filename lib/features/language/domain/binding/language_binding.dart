import 'package:sylvia_bond_provider/features/language/data/repository/localization_repo_interface.dart';
import 'package:sylvia_bond_provider/imports.dart';
import 'package:sylvia_bond_provider/features/language/presentation/controller/localization_controller.dart';
import '../../data/repository/localization_repo.dart';

class LanguageBinding extends Bindings {
  @override
  void dependencies() {
    // repo
    Get.lazyPut<LocalizationRepo>(() => LocalizationRepoImpl(prefs: Get.find()));

    // controller
    Get.lazyPut(() => LocalizationController(localizationRepo: Get.find()));
  }
}
