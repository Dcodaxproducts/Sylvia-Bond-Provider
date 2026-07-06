import '../../data/model/models.dart';

abstract class BusinessInfoService {
  Future<BusinessInfoModel> getBusinessInfo();

  Future<BusinessInfoModel?> updateBusinessInfo({required BusinessInfoRequestModel request});
}
