import 'package:sylvia_bond_provider/imports.dart';

class StoreAddressFields extends StatelessWidget {
  final TextEditingController line1Controller;
  final TextEditingController cityController;
  final TextEditingController stateController;
  final TextEditingController countryController;
  final TextEditingController postalCodeController;

  const StoreAddressFields({
    required this.line1Controller,
    required this.cityController,
    required this.stateController,
    required this.countryController,
    required this.postalCodeController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('store_address_section'),
      children: <Widget>[
        CustomTextField(
          fieldKey: const ValueKey<String>('store_line1_field'),
          controller: line1Controller,
          labelText: 'address_line_1'.tr,
          prefixIcon: Iconsax.location,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'address_line_1'),
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: CustomTextField(
                fieldKey: const ValueKey<String>('store_city_field'),
                controller: cityController,
                labelText: 'city'.tr,
                prefixIcon: Iconsax.building,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: CustomTextField(
                fieldKey: const ValueKey<String>('store_state_field'),
                controller: stateController,
                labelText: 'state'.tr,
                prefixIcon: Iconsax.map,
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: CustomTextField(
                fieldKey: const ValueKey<String>('store_country_field'),
                controller: countryController,
                labelText: 'country'.tr,
                prefixIcon: Iconsax.global,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: CustomTextField(
                fieldKey: const ValueKey<String>('store_postal_code_field'),
                controller: postalCodeController,
                labelText: 'postal_code'.tr,
                prefixIcon: Iconsax.sms_tracking,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
