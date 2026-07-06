import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodPreviewCard extends StatelessWidget {
  final PayoutMethodModel method;
  final VoidCallback onEdit;

  const PayoutMethodPreviewCard({required this.method, required this.onEdit, super.key});

  @override
  Widget build(BuildContext context) {
    return PayoutOutlinedCard(
      padding: AppPadding.p16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('payout_method'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 16.sp),
          Container(
            padding: AppPadding.p16,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.r14,
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48.sp,
                  height: 48.sp,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.r14),
                  child: Icon(method.type.icon, color: AppColors.primary, size: 24.sp),
                ),
                SizedBox(width: 14.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        method.titleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font14.copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        method.subtitleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font12.copyWith(
                          color: context.theme.hintColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onEdit,
                  child: Text(
                    'edit'.tr,
                    style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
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
