import 'package:sylvia_bond_provider/features/profile/data/repository/profile_repo.dart';
import 'package:sylvia_bond_provider/features/profile/data/repository/profile_repo_impl.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service_impl.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepo>(() => ProfileRepoImpl(apiClient: Get.find()));
    Get.lazyPut<ProfileService>(() => ProfileServiceImpl(profileRepo: Get.find()));
    Get.lazyPut<ProfileController>(() => ProfileController(profileService: Get.find()));
  }
}
