import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('items architecture', () {
    test('model files are focused and models.dart is only a barrel', () {
      final File barrel = File('lib/features/items/data/model/models.dart');
      expect(barrel.existsSync(), isTrue);

      final String source = barrel.readAsStringSync();
      expect(source, contains("export 'inventory_item_model.dart';"));
      expect(source, contains("export 'inventory_list_model.dart';"));
      expect(source, contains("export 'inventory_query_model.dart';"));
      expect(source, contains("export 'inventory_stats_model.dart';"));
      expect(source, isNot(contains('dummy')));
      expect(source, isNot(contains('class ')));

      final List<String> expectedFiles = <String>[
        'lib/features/items/data/model/inventory_item_model.dart',
        'lib/features/items/data/model/inventory_list_model.dart',
        'lib/features/items/data/model/inventory_query_model.dart',
        'lib/features/items/data/model/inventory_stats_model.dart',
      ];

      for (final String path in expectedFiles) {
        expect(File(path).existsSync(), isTrue, reason: '$path should exist');
      }

      expect(File('lib/features/items/data/model/item_models.dart').existsSync(), isFalse);
      expect(Directory('lib/features/items/data/model/dummy').existsSync(), isFalse);
    });
  });
}
