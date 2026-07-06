import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('offers architecture', () {
    test('model files are focused and models.dart is only a barrel', () {
      final File barrel = File('lib/features/offers/data/model/models.dart');
      expect(barrel.existsSync(), isTrue);

      final String source = barrel.readAsStringSync();
      expect(source, contains("export 'offer_list_model.dart';"));
      expect(source, contains("export 'offer_model.dart';"));
      expect(source, contains("export 'offer_query_model.dart';"));
      expect(source, contains("export 'offer_request_model.dart';"));
      expect(source, isNot(contains('dummy')));
      expect(source, isNot(contains('class ')));

      final List<String> expectedFiles = <String>[
        'lib/features/offers/data/model/offer_list_model.dart',
        'lib/features/offers/data/model/offer_model.dart',
        'lib/features/offers/data/model/offer_query_model.dart',
        'lib/features/offers/data/model/offer_request_model.dart',
      ];

      for (final String path in expectedFiles) {
        expect(File(path).existsSync(), isTrue, reason: '$path should exist');
      }

      expect(File('lib/features/offers/data/model/offer_models.dart').existsSync(), isFalse);
      expect(Directory('lib/features/offers/data/model/dummy').existsSync(), isFalse);
    });
  });
}
