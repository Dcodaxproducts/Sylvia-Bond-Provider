import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dashboard and route filter controls use the shared tab widget', () {
    final List<String> filterFiles = <String>[
      'lib/features/items/presentation/widgets/inventory/items_filter_tabs.dart',
      'lib/features/offers/presentation/widgets/list/offers_filter_tabs.dart',
      'lib/features/orders/presentation/widgets/order_status_filter_tabs.dart',
      'lib/features/refunds/presentation/widgets/filters/refund_status_tabs.dart',
      'lib/features/history/presentation/widgets/analytics/history_status_filter_tabs.dart',
      'lib/features/history/presentation/widgets/filters/history_analytics_range_tabs.dart',
      'lib/features/ratings/presentation/widgets/reviews/review_filter_row.dart',
      'lib/features/notifications/presentation/widgets/list/notification_filter_tabs.dart',
      'lib/features/payouts/presentation/view/payout_history_screen.dart',
    ];

    expect(File('lib/core/widgets/app_filter_tabs.dart').existsSync(), isTrue);
    expect(
      File('lib/imports.dart').readAsStringSync(),
      contains("export 'core/widgets/app_filter_tabs.dart';"),
    );

    for (final String path in filterFiles) {
      final String source = File(path).readAsStringSync();
      expect(source, contains('AppFilterTabs'), reason: '$path should use the shared filter tabs widget');
      expect(source, isNot(contains('ChoiceChip')), reason: '$path should not hand-roll chip styling');
    }
  });
}
