import 'package:sylvia_bond_provider/features/business_info/data/repository/business_info_repo.dart';
import 'package:sylvia_bond_provider/features/business_info/data/repository/business_info_repo_impl.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service_impl.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/controller/business_info_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessInfoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BusinessInfoRepo>(() => BusinessInfoRepoImpl(apiClient: Get.find()));
    Get.lazyPut<BusinessInfoService>(() => BusinessInfoServiceImpl(businessInfoRepo: Get.find()));
    Get.lazyPut<BusinessInfoController>(() => BusinessInfoController(businessInfoService: Get.find()));
  }
}
