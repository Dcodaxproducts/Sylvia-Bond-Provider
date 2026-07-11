import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_form_state.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupAccountStep extends StatelessWidget {
  final SignupFormState formState;

  const SignupAccountStep({required this.formState, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('create_provider_account'.tr, style: context.font28.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 8.sp),
        Text('create_account_subtitle'.tr, style: context.font16.copyWith(color: context.theme.hintColor)),
        SizedBox(height: 16.sp),
        CustomTextField(
          controller: formState.firstNameController,
          labelText: 'first_name'.tr,
          hintText: 'provider_first_name_hint'.tr,
          prefixIcon: Iconsax.user,
          textInputAction: TextInputAction.next,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'first_name'),
        ),
        CustomTextField(
          controller: formState.lastNameController,
          labelText: 'last_name'.tr,
          hintText: 'provider_last_name_hint'.tr,
          prefixIcon: Iconsax.user,
          textInputAction: TextInputAction.next,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'last_name'),
        ),
        CustomTextField(
          controller: formState.emailController,
          labelText: 'email'.tr,
          hintText: 'example@xyz.com'.tr,
          prefixIcon: Iconsax.sms,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: AppFormValidator.email,
        ),
        CustomTextField(
          controller: formState.contactNumberController,
          labelText: 'contact_number'.tr,
          hintText: 'contact_number_hint'.tr,
          prefixIcon: Iconsax.call,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          validator: (String? value) => AppFormValidator.required(value, fieldKey: 'contact_number'),
        ),
        CustomTextField(
          controller: formState.passwordController,
          labelText: 'password'.tr,
          hintText: 'provider_password_hint'.tr,
          obscureText: true,
          prefixIcon: Iconsax.lock,
          suffixIcon: Iconsax.eye_slash,
          validator: AppFormValidator.password,
        ),
      ],
    );
  }
}
