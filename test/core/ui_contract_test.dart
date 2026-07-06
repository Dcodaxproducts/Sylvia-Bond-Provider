import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('choice chips are text-only without selected check icons', () {
    final Iterable<File> dartFiles = Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));

    for (final File file in dartFiles) {
      final String source = file.readAsStringSync();
      if (!source.contains('ChoiceChip(')) continue;

      final int chipCount = RegExp(r'ChoiceChip\(').allMatches(source).length;
      final int textOnlyCount = RegExp(r'showCheckmark:\s*false').allMatches(source).length;
      expect(
        textOnlyCount,
        greaterThanOrEqualTo(chipCount),
        reason: '${file.path} ChoiceChip must be text-only.',
      );
      expect(source, isNot(contains('avatar:')), reason: '${file.path} ChoiceChip must not show icons.');
    }
  });

  test('action chips are text-only without avatars', () {
    final Iterable<File> dartFiles = Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));

    for (final File file in dartFiles) {
      final String source = file.readAsStringSync();
      if (!source.contains('ActionChip(')) continue;

      final List<String> chunks = source.split('ActionChip(').skip(1).toList(growable: false);
      for (final String chunk in chunks) {
        final int end = chunk.indexOf('),');
        final String snippet = chunk.substring(0, end == -1 ? chunk.length : end + 2);
        expect(snippet, isNot(contains('avatar:')), reason: '${file.path} ActionChip must not show icons.');
      }
    }
  });

  test('pushed route headers live in Scaffold.appBar, not in scroll bodies', () {
    const List<String> routeFiles = <String>[
      'lib/features/items/presentation/view/add_item_screen.dart',
      'lib/features/items/presentation/view/edit_item_screen.dart',
      'lib/features/offers/presentation/view/create_offer_screen.dart',
      'lib/features/offers/presentation/view/offer_detail_screen.dart',
      'lib/features/orders/presentation/view/order_details_screen.dart',
      'lib/features/history/presentation/view/order_history_performance_screen.dart',
      'lib/features/history/presentation/view/performance_analytics_screen.dart',
      'lib/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart',
      'lib/features/ratings/presentation/widgets/shared/ratings_route_scaffold.dart',
    ];

    for (final String path in routeFiles) {
      final String source = File(path).readAsStringSync();
      expect(source, contains('appBar:'), reason: '$path should use Scaffold.appBar.');
      expect(source, isNot(contains('AppRouteHeader(')), reason: '$path header should not scroll with body.');
    }
  });

  test('dashboard tab headers live in fixed app bars, not scroll bodies', () {
    const List<String> tabFiles = <String>[
      'lib/features/home/presentation/view/home_screen.dart',
      'lib/features/items/presentation/view/items_screen.dart',
      'lib/features/orders/presentation/view/orders_screen.dart',
      'lib/features/offers/presentation/view/offers_screen.dart',
      'lib/features/settings/presentation/view/settings_screen.dart',
    ];

    for (final String path in tabFiles) {
      final String source = File(path).readAsStringSync();
      expect(source, contains('appBar:'), reason: '$path should keep its header outside the scroll body.');
    }

    final String dashboardSource = File(
      'lib/features/dashboard/presentation/view/dashboard_screen.dart',
    ).readAsStringSync();
    expect(
      dashboardSource,
      isNot(contains('body: SafeArea(')),
      reason: 'Dashboard shell should not own tab top padding; tab Scaffolds own app bars.',
    );

    const Map<String, List<String>> scrollBodyForbiddenMarkers = <String, List<String>>{
      'lib/features/home/presentation/view/home_screen.dart': <String>['HomeHeader('],
      'lib/features/items/presentation/widgets/inventory/items_inventory_view.dart': <String>[
        "'inventory'.tr",
      ],
      'lib/features/orders/presentation/widgets/assigned_orders_list_view.dart': <String>['OrdersHeader('],
      'lib/features/offers/presentation/widgets/list/offers_list_view.dart': <String>[
        "'promotional_offers'.tr",
      ],
      'lib/features/settings/presentation/view/settings_screen.dart': <String>[
        "'profile'.tr, style:",
        'SettingsProfileHeader()',
      ],
    };

    for (final MapEntry<String, List<String>> entry in scrollBodyForbiddenMarkers.entries) {
      final String source = File(entry.key).readAsStringSync();
      final int bodyIndex = source.indexOf('body:');
      final String bodySource = bodyIndex == -1 ? source : source.substring(bodyIndex);
      for (final String marker in entry.value) {
        expect(
          bodySource,
          isNot(contains(marker)),
          reason: '${entry.key} should not keep $marker inside scroll content.',
        );
      }
    }
  });
}
