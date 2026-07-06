import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/settings/domain/service/settings_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsController extends GetxController implements GetxService {
  static SettingsController get find => Get.find<SettingsController>();

  final SettingsService settingsService;

  SettingsController({required this.settingsService});

  SettingsData _data = SettingsStaticData.data;
  SettingsData get data => _data;

  List<SectionModel> get sections => _data.sections;

  List<PrivacyInfoModel> get privacySections => _data.privacySections;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    _isLoading = true;
    update();

    _data = settingsService.getSettingsData();
    _hasLoaded = true;
    _isLoading = false;
    update();
  }
}
