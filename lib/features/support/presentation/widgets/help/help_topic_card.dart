import 'package:sylvia_bond_provider/features/support/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HelpTopicCard extends StatelessWidget {
  final HelpTopicModel topic;

  const HelpTopicCard({required this.topic, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('help_topic_${topic.id}'),
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40.sp,
            height: 40.sp,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.r12,
            ),
            child: Icon(topic.icon, color: AppColors.primary, size: 20.sp),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(topic.titleKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
                SizedBox(height: 6.sp),
                Text(
                  topic.bodyKey.tr,
                  style: context.font12.copyWith(
                    color: context.theme.hintColor,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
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
