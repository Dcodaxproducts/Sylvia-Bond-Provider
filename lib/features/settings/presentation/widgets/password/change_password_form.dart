import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/forget_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('change_password'.tr, style: context.font22.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 8.sp),
        Text(
          'change_password_subtitle'.tr,
          style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
        ),
        SizedBox(height: 24.sp),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              CustomTextField(
                controller: _oldPasswordController,
                labelText: 'old_password'.tr,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                obscureText: true,
                textInputAction: TextInputAction.next,
                validator: (String? value) => AppFormValidator.required(value, fieldKey: 'old_password'),
              ),
              CustomTextField(
                controller: _newPasswordController,
                labelText: 'new_password'.tr,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                obscureText: true,
                textInputAction: TextInputAction.next,
                validator: AppFormValidator.password,
              ),
              CustomTextField(
                controller: _confirmPasswordController,
                labelText: 'confirm_password'.tr,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                obscureText: true,
                validator: (String? value) =>
                    AppFormValidator.confirmPassword(value, _newPasswordController.text),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => AppNav.push(const ForgetScreen()),
            child: Text('forgot_password'.tr),
          ),
        ),
        SizedBox(height: 22.sp),
        SizedBox(
          width: double.infinity,
          height: 50.sp,
          child: GetBuilder<AuthController>(
            autoRemove: false,
            builder: (AuthController controller) => PrimaryButton(
              text: 'reset_password',
              isLoading: controller.isLoading,
              onPressed: () async => await _submit(controller),
            ),
          ),
        ),
        SizedBox(height: 24.sp),
        Text('active_sessions'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 12.sp),
        Container(
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36.sp,
                height: 36.sp,
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: AppRadius.r12),
                child: Icon(Iconsax.mobile, color: const Color(0xFF64748B), size: 20.sp),
              ),
              SizedBox(width: 10.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('iphone_15_pro'.tr, style: context.font12.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 2.sp),
                    Text(
                      'london_uk_active_now'.tr,
                      style: context.font10.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 7.sp,
                height: 7.sp,
                decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submit(AuthController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bool changed = await controller.changePassword(
      currentPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (!changed) return;

    AppToast.success('password_changed');
  }
}
