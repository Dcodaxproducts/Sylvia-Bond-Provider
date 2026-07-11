import 'package:sylvia_bond_provider/imports.dart';

enum DocumentStatus {
  pending('PENDING', 'pending', AppColors.warning, Iconsax.clock),
  approved('APPROVED', 'approved', AppColors.success, Iconsax.tick_circle),
  rejected('REJECTED', 'rejected', AppColors.error, Iconsax.close_circle),
  unknown('UNKNOWN', 'unknown', AppColors.neutral, Iconsax.info_circle);

  const DocumentStatus(this.apiValue, this.labelKey, this.color, this.icon);

  final String apiValue;
  final String labelKey;
  final Color color;
  final IconData icon;
}
