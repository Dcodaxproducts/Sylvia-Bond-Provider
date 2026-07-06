import 'package:sylvia_bond_provider/imports.dart';

enum HistoryOrderStatus {
  all('all', 'ALL', AppColors.primary, Color(0x1A8429A5)),
  completed('completed', 'COMPLETED', Color(0xFF16A34A), Color(0xFFE8F8EE)),
  pending('pending', 'PENDING', Color(0xFFD97706), Color(0xFFFFF2D7)),
  cancelled('cancelled', 'CANCELLED', Color(0xFFDC2626), Color(0xFFFEE2E2)),
  draft('draft', 'DRAFT', Color(0xFF64748B), Color(0xFFF1F5F9));

  const HistoryOrderStatus(this.labelKey, this.apiValue, this.foregroundColor, this.backgroundColor);

  final String labelKey;
  final String apiValue;
  final Color foregroundColor;
  final Color backgroundColor;
}
