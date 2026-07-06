import 'package:sylvia_bond_provider/features/support/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SupportOptionCard extends StatelessWidget {
  final SupportOptionModel option;
  final VoidCallback onTap;
  final bool isLoading;

  const SupportOptionCard({required this.option, required this.onTap, this.isLoading = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        key: ValueKey<String>('support_option_${option.id}'),
        borderRadius: AppRadius.r14,
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r14,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36.sp,
                height: 36.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: AppRadius.r12,
                ),
                child: Icon(option.actionType.icon, color: AppColors.primary, size: 18.sp),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(option.titleKey.tr, style: context.font12.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 3.sp),
                    Text(
                      option.subtitleKey.tr,
                      style: context.font10.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                SizedBox(
                  key: ValueKey<String>('support_option_${option.id}_loading'),
                  width: 18.sp,
                  height: 18.sp,
                  child: CircularProgressIndicator(strokeWidth: 2.sp, color: AppColors.primary),
                )
              else
                Icon(Iconsax.arrow_right_3, size: 16.sp, color: context.theme.hintColor),
            ],
          ),
        ),
      ),
    );
  }
}
