import '../../data/model/models.dart';
import '../../data/repository/settings_repo.dart';
import 'settings_service.dart';

class SettingsServiceImpl implements SettingsService {
  final SettingsRepo settingsRepo;

  const SettingsServiceImpl({required this.settingsRepo});

  @override
  SettingsData getSettingsData() => settingsRepo.getSettingsData();
}
