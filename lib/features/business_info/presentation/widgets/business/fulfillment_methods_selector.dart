import 'package:sylvia_bond_provider/core/widgets/primary_switch.dart';
import 'package:sylvia_bond_provider/features/business_info/data/enum/fulfillment_method.dart';
import 'package:sylvia_bond_provider/imports.dart';

class FulfillmentMethodsSelector extends StatelessWidget {
  final ValueNotifier<Set<FulfillmentMethod>> selectedMethods;
  final ValueNotifier<bool> autoAcceptOrders;

  const FulfillmentMethodsSelector({
    required this.selectedMethods,
    required this.autoAcceptOrders,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('fulfillment_methods_section'),
      children: <Widget>[
        ValueListenableBuilder<Set<FulfillmentMethod>>(
          valueListenable: selectedMethods,
          builder: (BuildContext context, Set<FulfillmentMethod> selected, Widget? child) {
            return Column(
              children: FulfillmentMethod.values
                  .map(
                    (FulfillmentMethod method) => _FulfillmentMethodTile(
                      method: method,
                      selected: selected.contains(method),
                      onTap: () => _toggleMethod(method),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),
        SizedBox(height: 12.sp),
        _AutoAcceptOrdersTile(autoAcceptOrders: autoAcceptOrders),
      ],
    );
  }

  void _toggleMethod(FulfillmentMethod method) {
    final Set<FulfillmentMethod> nextMethods = Set<FulfillmentMethod>.from(selectedMethods.value);
    if (nextMethods.contains(method)) {
      nextMethods.remove(method);
    } else {
      nextMethods.add(method);
    }
    selectedMethods.value = nextMethods;
  }
}

class _FulfillmentMethodTile extends StatelessWidget {
  final FulfillmentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _FulfillmentMethodTile({required this.method, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.sp),
      child: InkWell(
        key: ValueKey<String>('fulfillment_method_${method.apiValue}'),
        borderRadius: AppRadius.r16,
        onTap: onTap,
        child: Container(
          padding: AppPadding.p16,
          decoration: ShapeDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : context.theme.scaffoldBackgroundColor,
            shape: AppRadius.r16Shape.copyWith(
              side: BorderSide(color: selected ? AppColors.primary : context.theme.dividerColor),
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(method.icon, size: 22.sp, color: selected ? AppColors.primary : context.theme.hintColor),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(method.labelKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
                    SizedBox(height: 2.sp),
                    Text(
                      method.subtitleKey.tr,
                      style: context.font12.copyWith(color: context.theme.hintColor),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Iconsax.tick_circle : Iconsax.add_circle,
                size: 22.sp,
                color: selected ? AppColors.primary : context.theme.hintColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoAcceptOrdersTile extends StatelessWidget {
  final ValueNotifier<bool> autoAcceptOrders;

  const _AutoAcceptOrdersTile({required this.autoAcceptOrders});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: autoAcceptOrders,
      builder: (BuildContext context, bool enabled, Widget? child) {
        return Container(
          padding: AppPadding.p16,
          decoration: ShapeDecoration(
            color: context.theme.scaffoldBackgroundColor,
            shape: AppRadius.r16Shape.copyWith(side: BorderSide(color: context.theme.dividerColor)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'automatic_order_acceptance'.tr,
                      style: context.font14.copyWith(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 2.sp),
                    Text(
                      'automatic_order_acceptance_subtitle'.tr,
                      style: context.font12.copyWith(color: context.theme.hintColor),
                    ),
                  ],
                ),
              ),
              PrimarySwitch(
                key: const ValueKey<String>('auto_accept_orders_switch'),
                enabled: autoAcceptOrders,
              ),
            ],
          ),
        );
      },
    );
  }
}
