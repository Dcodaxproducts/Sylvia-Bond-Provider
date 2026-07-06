import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderTimelineCard extends StatelessWidget {
  final List<OrderTimelineStepModel> steps;

  const OrderTimelineCard({required this.steps, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('order_timeline_card'),
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('tracking_timeline'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
          SizedBox(height: 18.sp),
          for (int index = 0; index < steps.length; index += 1)
            OrderTimelineStepTile(step: steps[index], isLast: index == steps.length - 1),
        ],
      ),
    );
  }
}

class OrderTimelineStepTile extends StatelessWidget {
  final OrderTimelineStepModel step;
  final bool isLast;

  const OrderTimelineStepTile({required this.step, required this.isLast, super.key});

  @override
  Widget build(BuildContext context) {
    final Color markerColor = step.completed || step.active ? AppColors.primary : const Color(0xFFE2E8F0);
    final Color textColor = step.active ? AppColors.primary : context.theme.textTheme.bodyMedium!.color!;
    final Color subtitleColor = step.active ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                width: 28.sp,
                height: 28.sp,
                decoration: BoxDecoration(
                  color: step.completed || step.active ? AppColors.primary : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                  border: step.active ? Border.all(color: AppColors.primary, width: 2.sp) : null,
                ),
                child: Icon(
                  step.completed ? Iconsax.tick_circle : (step.active ? Iconsax.truck_fast : Iconsax.home_2),
                  color: step.completed || step.active ? Colors.white : const Color(0xFF94A3B8),
                  size: 15.sp,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.sp,
                    margin: EdgeInsets.symmetric(vertical: 3.sp),
                    color: markerColor,
                  ),
                ),
            ],
          ),
          SizedBox(width: 16.sp),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    step.titleKey.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font14.copyWith(color: textColor, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 3.sp),
                  Text(
                    step.subtitleKey.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font12.copyWith(color: subtitleColor, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
