import 'package:sylvia_bond_provider/imports.dart';

class OfferItemSelectionCard extends StatelessWidget {
  const OfferItemSelectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.card,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 58.sp,
            height: 58.sp,
            padding: AppPadding.p8,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: AppRadius.r16,
            ),
            child: const AppImage(asset: Images.paymentGiftIcon, fit: BoxFit.contain),
          ),
          SizedBox(width: 14.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'premium_saas_bundle'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font16.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.sp),
                Text(
                  'selected_for_this_offer'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font12.copyWith(color: context.theme.hintColor),
                ),
              ],
            ),
          ),
          Icon(Iconsax.arrow_right_3, size: 22.sp, color: context.theme.iconTheme.color),
        ],
      ),
    );
  }
}
