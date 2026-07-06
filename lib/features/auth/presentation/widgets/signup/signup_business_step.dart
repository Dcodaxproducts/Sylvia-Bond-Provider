import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_form_state.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_category_dropdown.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_info_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupBusinessStep extends StatelessWidget {
  final SignupFormState formState;

  const SignupBusinessStep({required this.formState, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('business_details'.tr, style: context.font28.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 8.sp),
        Text('business_details_subtitle'.tr, style: context.font16.copyWith(color: context.theme.hintColor)),
        SizedBox(height: 16.sp),
        CustomTextField(
          controller: formState.businessNameController,
          labelText: 'business_name'.tr,
          hintText: 'business_name_hint'.tr,
          textInputAction: TextInputAction.next,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'business_name'),
        ),
        const SignupCategoryDropdown(),
        CustomTextField(
          controller: formState.taxIdController,
          labelText: 'tax_id_vat_number'.tr,
          hintText: 'tax_id_hint'.tr,
          textInputAction: TextInputAction.next,
        ),
        CustomTextField(
          controller: formState.businessAddressController,
          labelText: 'business_address'.tr,
          hintText: 'business_address_hint'.tr,
          maxLines: 3,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'business_address'),
        ),
        SizedBox(height: 24.sp),
        const SignupInfoCard(titleKey: 'why_invite_friends', messageKey: 'provider_signup_info_message'),
      ],
    );
  }
}
