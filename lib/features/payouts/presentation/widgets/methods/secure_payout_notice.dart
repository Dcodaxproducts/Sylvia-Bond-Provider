import 'package:sylvia_bond_provider/imports.dart';

class SecurePayoutNotice extends StatelessWidget {
  const SecurePayoutNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.r16,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Iconsax.shield_tick, color: AppColors.primary, size: 22.sp),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('secure_encrypted'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 6.sp),
                Text(
                  'secure_encrypted_body'.tr,
                  style: context.font12.copyWith(
                    color: context.theme.hintColor,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
