import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AnalyticsWeeklyRevenueCard extends StatelessWidget {
  final HistoryData data;

  const AnalyticsWeeklyRevenueCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r12,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'weekly_revenue'.tr,
                  style: context.font14.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ),
              Container(
                padding: AppPadding.only(left: 12, top: 5, right: 12, bottom: 5),
                decoration: BoxDecoration(color: const Color(0xFFE8F8EE), borderRadius: AppRadius.r100),
                child: Text(
                  data.analyticsRevenueDelta,
                  style: context.font10.copyWith(color: const Color(0xFF16A34A), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          Text(data.analyticsRevenue, style: context.font24.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 24.sp),
          SizedBox(
            key: const ValueKey<String>('history_weekly_bar_chart'),
            height: 146.sp,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (int index = 0; index < data.analyticsBars.length; index += 1)
                  Expanded(
                    child: _AnalyticsBar(
                      point: data.analyticsBars[index],
                      isSelected: index == data.analyticsBars.length - 1,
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

class _AnalyticsBar extends StatelessWidget {
  final HistoryChartPointModel point;
  final bool isSelected;

  const _AnalyticsBar({required this.point, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final double barHeight = (88.sp * point.normalizedValue).clamp(34.sp, 88.sp).toDouble();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Container(
          width: 28.sp,
          height: barHeight,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.06),
            borderRadius: AppRadius.r4,
          ),
        ),
        SizedBox(height: 10.sp),
        Text(
          point.labelKey.tr,
          style: context.font10.copyWith(
            color: isSelected ? AppColors.primary : context.theme.hintColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
