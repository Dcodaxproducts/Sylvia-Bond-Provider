import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ProfileController extends GetxController implements GetxService {
  static ProfileController get find => Get.find<ProfileController>();

  final ProfileService profileService;

  ProfileController({required this.profileService});

  ProfileModel _profile = ProfileModel.empty();
  ProfileModel get profile => _profile;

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
    loadProfile();
  }

  Future<void> loadProfile() async {
    _isLoading = true;
    update();
    _profile = await profileService.getProfile();
    _hasLoaded = true;
    _isLoading = false;
    update();
  }

  Future<bool> updateProfile({required ProfileRequestModel request}) async {
    _isSaving = true;
    update();
    final ProfileModel? profile = await profileService.updateProfile(request: request);
    _isSaving = false;
    if (profile == null) {
      update();
      return false;
    }
    _profile = profile;
    update();
    return true;
  }
}
