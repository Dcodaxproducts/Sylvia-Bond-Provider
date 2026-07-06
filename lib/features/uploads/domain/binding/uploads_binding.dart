import 'package:sylvia_bond_provider/features/uploads/data/repository/uploads_repo.dart';
import 'package:sylvia_bond_provider/features/uploads/data/repository/uploads_repo_impl.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service_impl.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class UploadsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UploadsRepo>(() => UploadsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<UploadsService>(() => UploadsServiceImpl(uploadsRepo: Get.find()));
    Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: Get.find()));
  }
}
