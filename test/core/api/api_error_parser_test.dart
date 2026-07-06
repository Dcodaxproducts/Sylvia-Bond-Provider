import 'package:flutter_test/flutter_test.dart';
import 'package:sylvia_bond_provider/core/api/error.dart';

void main() {
  group('ApiErrorParser', () {
    test('parses first validation message when top-level message is a list', () {
      const String body =
          '{"message":["password must be longer than or equal to 8 characters","email must be valid"]}';

      expect(ApiErrorParser.parse(body), 'password must be longer than or equal to 8 characters');
    });

    test('parses first validation message when nested error message is a list', () {
      const String body =
          '{"error":{"message":["businessName should not be empty","businessCategoryId should not be empty"]}}';

      expect(ApiErrorParser.parse(body), 'businessName should not be empty');
    });
  });
}
