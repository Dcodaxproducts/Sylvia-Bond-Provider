import 'package:sylvia_bond_provider/imports.dart';

class AnalyticsMetricCard extends StatelessWidget {
  final String titleKey;
  final String value;
  final String delta;
  final IconData icon;

  const AnalyticsMetricCard({
    required this.titleKey,
    required this.value,
    required this.delta,
    required this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.only(left: 12, top: 14, right: 12, bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.r16,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: AppColors.primary.withValues(alpha: 0.80), size: 14.sp),
              SizedBox(width: 3.sp),
              Expanded(
                child: Text(
                  titleKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          Text(value, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 4.sp),
          Text(
            'trend_up_delta'.trParams(<String, String>{'value': delta}),
            style: context.font10.copyWith(color: const Color(0xFF16A34A), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
