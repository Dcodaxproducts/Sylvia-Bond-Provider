import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/fulfillment_option_card.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_form_state.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupFulfillmentStep extends StatelessWidget {
  final SignupFormState formState;

  const SignupFulfillmentStep({required this.formState, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'final_step'.tr,
          style: context.font14.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 36.sp),
        Text('how_will_you_fulfill_orders'.tr, style: context.font26.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 8.sp),
        Text('fulfillment_setup_subtitle'.tr, style: context.font16.copyWith(color: context.theme.hintColor)),
        SizedBox(height: 18.sp),
        ValueListenableBuilder<String>(
          valueListenable: formState.selectedFulfillment,
          builder: (BuildContext context, String selected, Widget? child) {
            return Column(
              children: <Widget>[
                FulfillmentOptionCard(
                  titleKey: 'pickup_only',
                  subtitleKey: 'pickup_only_subtitle',
                  icon: Iconsax.shop,
                  selected: selected == 'pickup_only',
                  onTap: () => formState.selectedFulfillment.value = 'pickup_only',
                ),
                SizedBox(height: 14.sp),
                FulfillmentOptionCard(
                  titleKey: 'delivery_only',
                  subtitleKey: 'delivery_only_subtitle',
                  icon: Iconsax.truck_fast,
                  selected: selected == 'delivery_only',
                  onTap: () => formState.selectedFulfillment.value = 'delivery_only',
                ),
                SizedBox(height: 14.sp),
                FulfillmentOptionCard(
                  titleKey: 'both_methods',
                  subtitleKey: 'both_methods_subtitle',
                  icon: Iconsax.link,
                  selected: selected == 'both_methods',
                  onTap: () => formState.selectedFulfillment.value = 'both_methods',
                ),
              ],
            );
          },
        ),
        SizedBox(height: 14.sp),
        ValueListenableBuilder<bool>(
          valueListenable: formState.automaticAcceptance,
          builder: (BuildContext context, bool enabled, Widget? child) {
            return Container(
              width: double.infinity,
              padding: AppPadding.p16,
              decoration: ShapeDecoration(
                color: context.theme.cardColor,
                shape: AppRadius.r16Shape.copyWith(side: BorderSide(color: context.theme.dividerColor)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'automatic_order_acceptance'.tr,
                          style: context.font16.copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 8.sp),
                        Text(
                          'automatic_order_acceptance_subtitle'.tr,
                          style: context.font14.copyWith(color: context.theme.hintColor),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: enabled,
                    onChanged: (bool value) => formState.automaticAcceptance.value = value,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
