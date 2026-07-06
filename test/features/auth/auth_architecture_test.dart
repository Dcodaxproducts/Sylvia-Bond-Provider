import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('auth architecture', () {
    test('auth model barrel does not contain concrete model classes', () {
      final String source = File('lib/features/auth/data/model/models.dart').readAsStringSync();

      expect(RegExp(r'^class\s+', multiLine: true).allMatches(source), isEmpty);
    });

    test('auth model names do not repeat feature or app context', () {
      final Iterable<File> modelFiles = Directory(
        'lib/features/auth/data/model',
      ).listSync().whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final Iterable<String> fileNames = modelFiles.map((File file) => file.uri.pathSegments.last);
      final String source = modelFiles.map((File file) => file.readAsStringSync()).join('\n');

      expect(fileNames, contains('models.dart'));
      expect(fileNames, isNot(contains('auth_models.dart')));
      expect(fileNames.where((String name) => name.startsWith('auth_')), isEmpty);
      expect(fileNames.where((String name) => name.contains('provider')), isEmpty);

      for (final String className in <String>[
        'AuthLoginResultModel',
        'AuthResponseModel',
        'AuthSessionModel',
        'AuthUserModel',
        'RegisterProviderLocationRequestModel',
        'RegisterProviderRequestModel',
      ]) {
        expect(source, isNot(contains('class $className')));
      }
    });

    test('single-field request model wrappers are not present', () {
      final Iterable<File> modelFiles = Directory(
        'lib/features/auth/data/model',
      ).listSync().whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final String source = modelFiles.map((File file) => file.readAsStringSync()).join('\n');

      for (final String className in <String>[
        'RefreshTokenRequestModel',
        'ForgotPasswordRequestModel',
        'ResendOtpRequestModel',
        'ResendVerificationEmailRequestModel',
        'VerifyEmailRequestModel',
      ]) {
        expect(source, isNot(contains('class $className')));
      }
    });

    test('auth repository stays api-only', () {
      final String repoSource = File('lib/features/auth/data/repository/auth_repo.dart').readAsStringSync();
      final String repoImplSource = File(
        'lib/features/auth/data/repository/auth_repo_impl.dart',
      ).readAsStringSync();

      expect(repoSource, isNot(contains('RequestModel')));
      expect(repoSource, isNot(contains('data/model')));
      expect(repoImplSource, isNot(contains('RequestModel')));
      expect(repoImplSource, isNot(contains('.toJson()')));
    });

    test('auth controller does not own flutter form primitives', () {
      final String source = File(
        'lib/features/auth/presentation/controller/auth_controller.dart',
      ).readAsStringSync();

      expect(source, isNot(contains('GlobalKey<FormState>')));
      expect(source, isNot(contains('TextEditingController')));
    });

    test('auth services depend only on repository abstractions for data access', () {
      final Iterable<File> serviceFiles = Directory(
        'lib/features/auth/domain/service',
      ).listSync().whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final String source = serviceFiles.map((File file) => file.readAsStringSync()).join('\n');

      for (final String forbidden in <String>[
        'ApiClient',
        'SharedPreferences',
        'SharedKeys',
        'updateHeader',
      ]) {
        expect(source, isNot(contains(forbidden)));
      }
    });

    test('auth data, domain, controller, and mixins do not own category lookup layer or state', () {
      final Iterable<File> authBoundaryFiles =
          <Directory>[
                Directory('lib/features/auth/data'),
                Directory('lib/features/auth/domain'),
                Directory('lib/features/auth/presentation/controller'),
                Directory('lib/features/auth/presentation/mixin'),
              ]
              .expand((Directory directory) => directory.listSync(recursive: true).whereType<File>())
              .where((File file) => file.path.endsWith('.dart'));
      final String source = authBoundaryFiles.map((File file) => file.readAsStringSync()).join('\n');

      for (final String forbidden in <String>[
        'CategoryRepo',
        'BusinessCategoryModel',
        'BusinessCategoryQueryModel',
        'getBusinessCategories',
        'loadBusinessCategories',
        'selectedBusinessCategory',
        'businessCategories',
      ]) {
        expect(source, isNot(contains(forbidden)));
      }
    });

    test('auth controllers and mixins do not access persistence directly', () {
      final Iterable<File> presentationStateFiles =
          <Directory>[
                Directory('lib/features/auth/presentation/controller'),
                Directory('lib/features/auth/presentation/mixin'),
              ]
              .expand((Directory directory) => directory.listSync().whereType<File>())
              .where((File file) => file.path.endsWith('.dart'));
      final String source = presentationStateFiles.map((File file) => file.readAsStringSync()).join('\n');

      for (final String forbidden in <String>['SharedPreferences', 'SharedKeys', 'prefs']) {
        expect(source, isNot(contains(forbidden)));
      }
    });

    test('auth extracted widgets live in plural widgets directory', () {
      expect(Directory('lib/features/auth/presentation/widget').existsSync(), isFalse);
      expect(Directory('lib/features/auth/presentation/widgets').existsSync(), isTrue);
    });

    test('auth presentation has no no-op tap handlers', () {
      final Iterable<File> authPresentationFiles = Directory(
        'lib/features/auth/presentation',
      ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final String source = authPresentationFiles.map((File file) => file.readAsStringSync()).join('\n');

      expect(source, isNot(contains('onPressed: () {}')));
      expect(source, isNot(contains('onTap: () {}')));
    });
  });
}
