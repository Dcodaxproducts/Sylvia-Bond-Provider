import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeMetricCard extends StatelessWidget {
  final HomeMetricModel metric;

  const HomeMetricCard({required this.metric, super.key});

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
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44.sp,
                height: 44.sp,
                decoration: BoxDecoration(
                  color: metric.color.withValues(alpha: 0.12),
                  borderRadius: AppRadius.r16,
                ),
                child: Icon(metric.icon, color: metric.color, size: 22.sp),
              ),
              const Spacer(),
              if (metric.badgeText != null)
                Container(
                  padding: AppPadding.only(left: 8, top: 4, right: 8, bottom: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.10),
                    borderRadius: AppRadius.r100,
                  ),
                  child: Text(
                    metric.badgeText!,
                    style: context.font10.copyWith(
                      color: const Color(0xFF16A34A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 14.sp),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(metric.value, style: context.font22.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 5.sp),
              Text(
                metric.labelKey.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.font12.copyWith(color: context.theme.hintColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
