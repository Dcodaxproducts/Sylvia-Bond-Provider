import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryCompletionCard extends StatelessWidget {
  final HistoryData data;
  final VoidCallback onOpenAnalytics;

  const HistoryCompletionCard({required this.data, required this.onOpenAnalytics, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: AppRadius.r12,
        onTap: onOpenAnalytics,
        child: Container(
          key: const ValueKey<String>('history_completion_summary_card'),
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r12,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'completion_rate'.tr,
                      style: context.font14.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    Row(
                      children: <Widget>[
                        Text(
                          data.completionRate,
                          style: context.font22.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(width: 28.sp),
                        Text(
                          data.completionDelta,
                          style: context.font12.copyWith(
                            color: const Color(0xFF16A34A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      data.completionTargetKey.tr,
                      style: context.font12.copyWith(
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.sp),
              Container(
                width: 52.sp,
                height: 52.sp,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF16A34A), width: 4.sp),
                ),
                child: Icon(Iconsax.medal_star, color: const Color(0xFF16A34A), size: 22.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
