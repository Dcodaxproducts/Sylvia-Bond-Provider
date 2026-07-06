import 'package:sylvia_bond_provider/imports.dart';

enum RefundStatus {
  all('all', 'ALL', AppColors.primary, Color(0x1A8429A5)),
  requested('requested', 'REQUESTED', Color(0xFFD97706), Color(0xFFFFF4D8)),
  approved('approved', 'APPROVED', Color(0xFF047857), Color(0xFFE0F7EA)),
  rejected('rejected', 'REJECTED', Color(0xFFDC2626), Color(0xFFFFE4E6)),
  refunded('refunded', 'REFUNDED', Color(0xFF2563EB), Color(0xFFE6F0FF)),
  failed('failed', 'FAILED', Color(0xFFB91C1C), Color(0xFFFEE2E2));

  const RefundStatus(this.labelKey, this.apiValue, this.foregroundColor, this.backgroundColor);

  final String labelKey;
  final String apiValue;
  final Color foregroundColor;
  final Color backgroundColor;
}
