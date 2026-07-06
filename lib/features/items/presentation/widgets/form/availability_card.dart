import 'package:sylvia_bond_provider/imports.dart';

class AvailabilityCard extends StatelessWidget {
  final ValueNotifier<bool> isAvailable;

  const AvailabilityCard({required this.isAvailable, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.r14,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('availability'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 4.sp),
                Text(
                  'availability_subtitle'.tr,
                  style: context.font12.copyWith(color: context.theme.hintColor),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: isAvailable,
            builder: (BuildContext context, bool value, Widget? child) {
              return Switch.adaptive(
                key: const ValueKey<String>('item_form_availability_switch'),
                value: value,
                onChanged: (bool nextValue) => isAvailable.value = nextValue,
                activeColor: Colors.white,
                activeTrackColor: AppColors.primary,
              );
            },
          ),
        ],
      ),
    );
  }
}
