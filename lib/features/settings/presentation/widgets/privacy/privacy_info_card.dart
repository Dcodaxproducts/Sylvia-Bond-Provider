import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PrivacyInfoCard extends StatelessWidget {
  final PrivacyInfoModel info;

  const PrivacyInfoCard({required this.info, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r14,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34.sp,
            height: 34.sp,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.r12,
            ),
            child: Icon(info.icon, color: AppColors.primary, size: 17.sp),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(info.titleKey.tr, style: context.font12.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 5.sp),
                Text(
                  info.bodyKey.tr,
                  style: context.font10.copyWith(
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
