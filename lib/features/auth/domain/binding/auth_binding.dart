import 'package:sylvia_bond_provider/imports.dart';
import '../../data/repository/auth_repo.dart';
import '../../data/repository/auth_repo_impl.dart';
import '../../data/repository/session_repo.dart';
import '../../data/repository/session_repo_impl.dart';
import '../../presentation/controller/auth_controller.dart';
import '../service/auth_service.dart';
import '../service/auth_service_impl.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRepo>(() => AuthRepoImpl(apiClient: Get.find()));
    Get.lazyPut<SessionRepo>(() => SessionRepoImpl(prefs: Get.find(), apiClient: Get.find()));
    Get.lazyPut<AuthService>(() => AuthServiceImpl(authRepo: Get.find(), sessionRepo: Get.find()));
    Get.lazyPut<AuthController>(() => AuthController(authService: Get.find()));
  }
}
