import 'package:sylvia_bond_provider/features/settings/data/repository/settings_repo.dart';
import 'package:sylvia_bond_provider/features/settings/data/repository/settings_repo_impl.dart';
import 'package:sylvia_bond_provider/features/settings/domain/service/settings_service.dart';
import 'package:sylvia_bond_provider/features/settings/domain/service/settings_service_impl.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/controller/settings_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsRepo>(() => const SettingsRepoImpl());
    Get.lazyPut<SettingsService>(() => SettingsServiceImpl(settingsRepo: Get.find()));
    Get.lazyPut<SettingsController>(() => SettingsController(settingsService: Get.find()));
  }
}
