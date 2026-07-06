import 'package:sylvia_bond_provider/core/widgets/primary_switch.dart';
import 'package:sylvia_bond_provider/features/business_info/data/enum/business_day.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessHoursEditor extends StatelessWidget {
  final Map<BusinessDay, ValueNotifier<bool>> openStates;
  final Map<BusinessDay, TextEditingController> openControllers;
  final Map<BusinessDay, TextEditingController> closeControllers;

  const BusinessHoursEditor({
    required this.openStates,
    required this.openControllers,
    required this.closeControllers,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('business_hours_section'),
      children: BusinessDay.values
          .map(
            (BusinessDay day) => _BusinessHourRow(
              day: day,
              isOpen: openStates[day]!,
              openController: openControllers[day]!,
              closeController: closeControllers[day]!,
            ),
          )
          .toList(growable: false),
    );
  }
}

class _BusinessHourRow extends StatelessWidget {
  final BusinessDay day;
  final ValueNotifier<bool> isOpen;
  final TextEditingController openController;
  final TextEditingController closeController;

  const _BusinessHourRow({
    required this.day,
    required this.isOpen,
    required this.openController,
    required this.closeController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp),
      child: ValueListenableBuilder<bool>(
        valueListenable: isOpen,
        builder: (BuildContext context, bool open, Widget? child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(day.labelKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
                  ),
                  PrimarySwitch(
                    key: ValueKey<String>('business_hour_${day.labelKey}_switch'),
                    enabled: isOpen,
                  ),
                ],
              ),
              SizedBox(height: 8.sp),
              Row(
                children: <Widget>[
                  Expanded(
                    child: CustomTextField(
                      fieldKey: ValueKey<String>('business_hour_${day.labelKey}_open_field'),
                      controller: openController,
                      labelText: 'open_time'.tr,
                      hintText: 'time_hint'.tr,
                      enabled: open,
                      prefixIcon: Iconsax.clock,
                      validator: open
                          ? (String? value) => AppFormValidator.required(value, fieldKey: 'open_time')
                          : null,
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: CustomTextField(
                      fieldKey: ValueKey<String>('business_hour_${day.labelKey}_close_field'),
                      controller: closeController,
                      labelText: 'close_time'.tr,
                      hintText: 'time_hint'.tr,
                      enabled: open,
                      prefixIcon: Iconsax.clock,
                      validator: open
                          ? (String? value) => AppFormValidator.required(value, fieldKey: 'close_time')
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
