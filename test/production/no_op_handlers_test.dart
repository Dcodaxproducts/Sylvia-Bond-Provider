import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('production source has no empty UI handlers', () {
    final RegExp emptyHandlerPattern = RegExp(
      r'on(?:Tap|Pressed|LongPress|[A-Z][A-Za-z0-9_]*):\s*(?:\([^)]*\)\s*)?(?:async\s*)?\{\s*\}',
      multiLine: true,
    );

    final List<String> offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart'))
        .expand((File file) {
          final String source = file.readAsStringSync();
          return emptyHandlerPattern
              .allMatches(source)
              .map((RegExpMatch match) => '${file.path}:${_lineFor(source, match.start)} ${match.group(0)}');
        })
        .toList(growable: false);

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('add payout method form only exposes backend-supported method creation', () {
    final String source = File(
      'lib/features/payouts/presentation/widgets/forms/add_payout_method_form.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('card_payout_method_unavailable')));
    expect(source, isNot(contains('PayoutMethodType.card')));
    expect(source, isNot(contains('add_card')));
  });
}

int _lineFor(String source, int offset) {
  return '\n'.allMatches(source.substring(0, offset)).length + 1;
}
