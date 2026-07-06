import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings stays a navigation hub and does not own feature APIs or feature API models', () {
    final Iterable<File> files = Directory(
      'lib/features/settings',
    ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));
    final String source = files.map((File file) => file.readAsStringSync()).join('\n');

    expect(source, isNot(contains('providerBusinessInfo')));
    expect(source, isNot(contains('notificationPreferences')));
    expect(source, isNot(contains('authMe')));
    expect(source, isNot(contains('NotificationSettingModel')));
    expect(source, isNot(contains('BusinessInfoModel')));
    expect(source, isNot(contains('ProfileModel')));
    expect(source, isNot(contains('ProfileRequestModel')));
    expect(source, isNot(contains('BusinessInfoRequestModel')));
    expect(source, isNot(contains('NotificationPreferencesRequestModel')));
  });
}
