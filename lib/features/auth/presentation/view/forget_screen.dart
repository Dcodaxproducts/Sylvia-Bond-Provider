import 'package:sylvia_bond_provider/features/auth/data/enum/otp_flow.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/otp.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_back_button.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_header.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_screen_shell.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ForgetScreen extends StatefulWidget {
  const ForgetScreen({super.key});

  @override
  State<ForgetScreen> createState() => _ForgetScreenState();
}

class _ForgetScreenState extends State<ForgetScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      top: const AuthBackButton(),
      bottomChildren: <Widget>[
        GetBuilder<AuthController>(
          builder: (AuthController controller) => PrimaryButton(
            text: 'verify',
            isLoading: controller.isLoading,
            onPressed: () async => await _submit(controller),
          ),
        ),
        SizedBox(height: 142.sp),
      ],
      children: <Widget>[
        const AuthHeader(
          titleKey: 'forgot_password',
          subtitleKey: 'no_worries_enter_email_below_and_send_you_code_reset_password',
        ),
        SizedBox(height: 16.sp),
        Form(
          key: _formKey,
          child: CustomTextField(
            controller: _emailController,
            labelText: 'email'.tr,
            hintText: 'example@xyz.com'.tr,
            prefixIcon: Iconsax.sms,
            keyboardType: TextInputType.emailAddress,
            validator: AppFormValidator.email,
          ),
        ),
      ],
    );
  }

  Future<void> _submit(AuthController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String email = _emailController.text.trim();
    final bool sent = await controller.forgotPassword(email);
    if (!sent) return;

    await AppNav.push(OtpScreen(flow: OtpFlow.passwordReset, email: email));
  }
}
