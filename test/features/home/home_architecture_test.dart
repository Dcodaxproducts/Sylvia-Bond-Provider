import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('home architecture', () {
    test('model files are focused and models.dart is only a barrel', () {
      final File barrel = File('lib/features/home/data/model/models.dart');
      expect(barrel.existsSync(), isTrue);

      final String barrelSource = barrel.readAsStringSync();
      expect(barrelSource, contains("export 'dashboard_model.dart';"));
      expect(barrelSource, contains("export 'provider_model.dart';"));
      expect(barrelSource, contains("export 'operational_summary_model.dart';"));
      expect(barrelSource, contains("export 'performance_model.dart';"));
      expect(barrelSource, contains("export 'metric_model.dart';"));
      expect(barrelSource, contains("export 'recent_order_model.dart';"));
      expect(barrelSource, isNot(contains('dummy')));
      expect(barrelSource, isNot(contains('class ')));

      final List<String> focusedFiles = <String>[
        'lib/features/home/data/model/dashboard_model.dart',
        'lib/features/home/data/model/provider_model.dart',
        'lib/features/home/data/model/operational_summary_model.dart',
        'lib/features/home/data/model/performance_model.dart',
        'lib/features/home/data/model/metric_model.dart',
        'lib/features/home/data/model/recent_order_model.dart',
      ];

      for (final String path in focusedFiles) {
        expect(File(path).existsSync(), isTrue, reason: '$path should exist');
      }

      expect(File('lib/features/home/data/model/home_models.dart').existsSync(), isFalse);
      expect(Directory('lib/features/home/data/model/dummy').existsSync(), isFalse);
    });
  });
}
