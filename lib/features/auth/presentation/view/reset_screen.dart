import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/success_screen.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_back_button.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_header.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_screen_shell.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ResetScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetScreen({required this.email, required this.otp, super.key});

  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      top: const AuthBackButton(),
      bottomChildren: <Widget>[
        GetBuilder<AuthController>(
          builder: (AuthController controller) => PrimaryButton(
            text: 'reset_password',
            isLoading: controller.isLoading,
            onPressed: () async => await _submit(controller),
          ),
        ),
        SizedBox(height: 142.sp),
      ],
      children: <Widget>[
        const AuthHeader(
          titleKey: 'create_new_password',
          subtitleKey: 'enter_verification_code_just_sent_email_address',
        ),
        SizedBox(height: 16.sp),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              CustomTextField(
                controller: _newPasswordController,
                labelText: 'new_password'.tr,
                hintText: '********'.tr,
                obscureText: true,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                textInputAction: TextInputAction.next,
                validator: AppFormValidator.password,
              ),
              CustomTextField(
                controller: _confirmPasswordController,
                labelText: 'confirm_password'.tr,
                hintText: '********'.tr,
                obscureText: true,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                validator: (String? value) =>
                    AppFormValidator.confirmPassword(value, _newPasswordController.text),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _submit(AuthController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bool reset = await controller.resetPassword(
      ResetPasswordRequestModel(
        email: widget.email,
        otp: widget.otp,
        newPassword: _newPasswordController.text,
      ),
    );
    if (!reset) return;

    await AppNav.push(
      const SuccessScreen(
        titleKey: 'password_changed',
        messageKey: 'your_password_changed_successfully',
        destination: LoginScreen(),
        buttonKey: 'log_in',
      ),
    );
  }
}
