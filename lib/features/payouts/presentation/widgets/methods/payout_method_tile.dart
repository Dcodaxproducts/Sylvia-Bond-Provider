import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodTile extends StatelessWidget {
  final PayoutMethodModel method;
  final bool selected;
  final VoidCallback? onTap;

  const PayoutMethodTile({required this.method, this.selected = false, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('payout_method_${method.id}'),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary.withValues(alpha: 0.08) : context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(
          color: selected ? AppColors.primary.withValues(alpha: 0.55) : context.theme.dividerColor,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.r16,
          onTap: onTap,
          child: Padding(
            padding: AppPadding.p16,
            child: Row(
              children: <Widget>[
                Container(
                  width: 42.sp,
                  height: 42.sp,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: AppRadius.r12,
                  ),
                  child: Icon(method.type.icon, color: AppColors.primary, size: 22.sp),
                ),
                SizedBox(width: 14.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              method.titleKey.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.font14.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (method.isVerified) ...<Widget>[
                            SizedBox(width: 8.sp),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 3.sp),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDFF8E8),
                                borderRadius: AppRadius.r100,
                              ),
                              child: Text(
                                'verified'.tr,
                                style: context.font8.copyWith(
                                  color: const Color(0xFF16A34A),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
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
                SizedBox(width: 10.sp),
                Icon(
                  selected ? Iconsax.tick_circle : Iconsax.arrow_right_3,
                  size: 20.sp,
                  color: selected ? AppColors.primary : context.theme.hintColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
