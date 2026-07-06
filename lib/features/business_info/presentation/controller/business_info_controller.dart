import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessInfoController extends GetxController implements GetxService {
  static BusinessInfoController get find => Get.find<BusinessInfoController>();

  final BusinessInfoService businessInfoService;

  BusinessInfoController({required this.businessInfoService});

  BusinessInfoModel _businessInfo = BusinessInfoModel.empty();
  BusinessInfoModel get businessInfo => _businessInfo;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  @override
  void onInit() {
    super.onInit();
    loadBusinessInfo();
  }

  Future<void> loadBusinessInfo() async {
    _isLoading = true;
    update();
    _businessInfo = await businessInfoService.getBusinessInfo();
    _hasLoaded = true;
    _isLoading = false;
    update();
  }

  Future<bool> updateBusinessInfo({required BusinessInfoRequestModel request}) async {
    _isSaving = true;
    update();
    final BusinessInfoModel? businessInfo = await businessInfoService.updateBusinessInfo(request: request);
    _isSaving = false;
    if (businessInfo == null) {
      update();
      return false;
    }
    _businessInfo = businessInfo;
    update();
    return true;
  }
}
