import '../../data/model/models.dart';

abstract class ProfileService {
  Future<ProfileModel> getProfile();

  Future<ProfileModel?> updateProfile({required ProfileRequestModel request});
}
