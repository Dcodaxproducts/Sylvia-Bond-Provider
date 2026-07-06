import 'package:sylvia_bond_provider/imports.dart';

enum OfferStatus {
  active('active', 'active_promotions', 'ACTIVE', Color(0xFF16A34A), Color(0xFFE8F8EE), true),
  scheduled('scheduled', 'scheduled', 'SCHEDULED', Color(0xFFF97316), Color(0xFFFFF0DD), true),
  expired('expired', 'expired', 'EXPIRED', Color(0xFF64748B), Color(0xFFE2E8F0), false),
  inactive('inactive', 'inactive', 'INACTIVE', Color(0xFF94A3B8), Color(0xFFF1F5F9), false),
  pending('pending', 'pending', 'PENDING', Color(0xFFEA580C), Color(0xFFFFEDD5), true),
  rejected('rejected', 'rejected', 'REJECTED', Color(0xFFDC2626), Color(0xFFFEE2E2), false);

  const OfferStatus(
    this.labelKey,
    this.sectionTitleKey,
    this.apiValue,
    this.foregroundColor,
    this.backgroundColor,
    this.isActive,
  );

  final String labelKey;
  final String sectionTitleKey;
  final String apiValue;
  final Color foregroundColor;
  final Color backgroundColor;
  final bool isActive;
}
