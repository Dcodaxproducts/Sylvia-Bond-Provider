import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature enum metadata is stored on enhanced enum values', () {
    const List<String> enumFiles = <String>[
      'lib/features/auth/data/enum/otp_flow.dart',
      'lib/features/history/data/enum/history_order_status.dart',
      'lib/features/items/data/enum/item_availability.dart',
      'lib/features/offers/data/enum/offer_discount_type.dart',
      'lib/features/offers/data/enum/offer_filter.dart',
      'lib/features/offers/data/enum/offer_status.dart',
      'lib/features/orders/data/enum/assigned_order_status.dart',
      'lib/features/payouts/data/enum/payout_status.dart',
      'lib/features/ratings/data/enum/review_status.dart',
    ];

    for (final String path in enumFiles) {
      final String source = File(path).readAsStringSync();

      expect(
        source,
        isNot(contains('switch (this)')),
        reason: '$path should use enum constructor fields for stable metadata, not switch getters.',
      );
      expect(
        source,
        contains('const '),
        reason: '$path should define enhanced enum const constructors for metadata fields.',
      );
      expect(source, contains('final '), reason: '$path should expose enum metadata as final fields.');
      expect(
        source,
        isNot(contains('fromBackend')),
        reason: '$path should not own backend parsing; parse in models/services using enum fields.',
      );
      expect(
        source,
        isNot(contains('fromIsActive')),
        reason: '$path should not own conversion helpers; choose enum values at the call site.',
      );
    }
  });
}
