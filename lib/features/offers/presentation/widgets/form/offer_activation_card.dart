import 'package:sylvia_bond_provider/imports.dart';

class OfferActivationCard extends StatelessWidget {
  final ValueNotifier<bool> isActive;

  const OfferActivationCard({required this.isActive, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.card,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.r16,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('activate_offer'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 4.sp),
                Text(
                  'activate_offer_subtitle'.tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.font12.copyWith(color: context.theme.hintColor),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.sp),
          ValueListenableBuilder<bool>(
            valueListenable: isActive,
            builder: (BuildContext context, bool value, Widget? child) {
              return Switch.adaptive(
                key: const ValueKey<String>('activate_offer_switch'),
                value: value,
                onChanged: (bool nextValue) => isActive.value = nextValue,
                activeColor: Colors.white,
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFE8EEF5),
              );
            },
          ),
        ],
      ),
    );
  }
}
