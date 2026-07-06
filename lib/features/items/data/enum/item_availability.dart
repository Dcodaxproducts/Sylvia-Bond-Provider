import 'package:sylvia_bond_provider/imports.dart';

enum ItemAvailability {
  active('active', 'ACTIVE', true, Color(0xFF16A34A)),
  inactive('inactive', 'INACTIVE', false, Color(0xFF94A3B8)),
  pending('pending', 'PENDING', false, Color(0xFFEA580C)),
  rejected('rejected', 'REJECTED', false, Color(0xFFDC2626));

  const ItemAvailability(this.labelKey, this.apiValue, this.isActive, this.labelColor);

  final String labelKey;
  final String apiValue;
  final bool isActive;
  final Color labelColor;
}
