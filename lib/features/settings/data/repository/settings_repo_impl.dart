import '../model/models.dart';
import 'settings_repo.dart';

class SettingsRepoImpl implements SettingsRepo {
  const SettingsRepoImpl();

  @override
  SettingsData getSettingsData() => SettingsStaticData.data;
}
