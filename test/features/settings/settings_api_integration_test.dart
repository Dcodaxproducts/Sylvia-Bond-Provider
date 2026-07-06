import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/settings/data/repository/settings_repo.dart';
import 'package:sylvia_bond_provider/features/settings/data/repository/settings_repo_impl.dart';
import 'package:sylvia_bond_provider/features/settings/domain/service/settings_service.dart';
import 'package:sylvia_bond_provider/features/settings/domain/service/settings_service_impl.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/controller/settings_controller.dart';

void main() {
  group('settings hub layer', () {
    test('repo and service expose local hub data only', () {
      const SettingsRepo repo = SettingsRepoImpl();
      const SettingsService service = SettingsServiceImpl(settingsRepo: repo);

      final SettingsData repoData = repo.getSettingsData();
      final SettingsData serviceData = service.getSettingsData();

      expect(repoData.sections.length, 6);
      expect(repoData.privacySections.length, 4);
      expect(serviceData.sections.first.titleKey, 'account');
    });

    test('controller loads hub sections without owning feature API state', () async {
      final SettingsController controller = SettingsController(
        settingsService: const SettingsServiceImpl(settingsRepo: SettingsRepoImpl()),
      );

      expect(controller.hasLoaded, isFalse);

      await controller.loadSettings();

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.sections.length, 6);
      expect(controller.privacySections.length, 4);
    });

    test('settings layers do not expose profile, business, or notification API ownership', () {
      final Iterable<File> modelFiles = Directory(
        'lib/features/settings/data/model',
      ).listSync().whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final Iterable<String> fileNames = modelFiles.map((File file) => file.uri.pathSegments.last);
      final String repoSource = File(
        'lib/features/settings/data/repository/settings_repo.dart',
      ).readAsStringSync();
      final String repoImplSource = File(
        'lib/features/settings/data/repository/settings_repo_impl.dart',
      ).readAsStringSync();
      final String serviceSource = Directory(
        'lib/features/settings/domain/service',
      ).listSync().whereType<File>().map((File file) => file.readAsStringSync()).join('\n');
      final String controllerSource = File(
        'lib/features/settings/presentation/controller/settings_controller.dart',
      ).readAsStringSync();
      final String bindingSource = File(
        'lib/features/settings/domain/binding/settings_binding.dart',
      ).readAsStringSync();

      expect(fileNames, containsAll(<String>['models.dart', 'item_model.dart', 'section_model.dart']));
      expect(fileNames, isNot(contains('profile_model.dart')));
      expect(fileNames, isNot(contains('business_info_model.dart')));
      expect(fileNames, isNot(contains('notification_setting_model.dart')));
      expect(repoSource, isNot(contains('ApiResult')));
      expect(repoSource, isNot(contains('Response')));
      expect(repoImplSource, isNot(contains('Endpoints.')));
      expect(serviceSource, isNot(contains('ApiClient')));
      expect(serviceSource, isNot(contains('SharedPreferences')));
      expect(controllerSource, isNot(contains('TextEditingController')));
      expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
      expect(controllerSource, isNot(contains('updateProfile')));
      expect(controllerSource, isNot(contains('updateBusinessInfo')));
      expect(controllerSource, isNot(contains('saveNotificationPreferences')));
      expect(bindingSource, contains('const SettingsRepoImpl()'));
      expect(bindingSource, isNot(contains('apiClient: Get.find()')));
    });
  });
}
