import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/data/enum/otp_flow.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/forget_screen.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/otp.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/register.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_footer_link.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_header.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_screen_shell.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_social_divider.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/social_login.dart';
import 'package:sylvia_bond_provider/imports.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final AuthController _controller;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _controller = AuthController.find;
    _emailController = TextEditingController(text: _controller.rememberedEmail);
    _passwordController = TextEditingController(text: _controller.rememberedPassword);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      bottomChildren: <Widget>[
        SizedBox(height: 28.sp),
        AuthFooterLink(
          prefixKey: 'dont_have_account',
          actionKey: 'sign_up_here',
          onTap: () => AppNav.pushReplacement(const RegisterScreen()),
        ),
        SizedBox(height: 8.sp),
      ],
      children: <Widget>[
        const AuthHeader(titleKey: 'welcome_back', subtitleKey: 'provider_sign_in_subtitle'),
        SizedBox(height: 14.sp),
        Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              CustomTextField(
                controller: _emailController,
                labelText: 'email'.tr,
                hintText: 'example@xyz.com'.tr,
                prefixIcon: Iconsax.sms,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: AppFormValidator.email,
              ),
              CustomTextField(
                controller: _passwordController,
                labelText: 'password'.tr,
                hintText: '********'.tr,
                obscureText: true,
                prefixIcon: Iconsax.lock,
                suffixIcon: Iconsax.eye_slash,
                validator: AppFormValidator.password,
              ),
            ],
          ),
        ),
        SizedBox(height: 8.sp),
        GetBuilder<AuthController>(
          builder: (AuthController controller) => Row(
            children: <Widget>[
              Checkbox(
                side: BorderSide(color: context.theme.dividerColor, width: 2.sp),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.r4),
                visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                value: controller.rememberMe,
                onChanged: controller.toggleRememberMe,
              ),
              SizedBox(width: 8.sp),
              Expanded(
                child: Text(
                  'remember_me'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font14.copyWith(color: context.theme.hintColor),
                ),
              ),
              SizedBox(width: 12.sp),
              Flexible(
                child: InkWell(
                  onTap: () => AppNav.push(const ForgetScreen()),
                  child: Text(
                    'forgot_password?'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.font14.copyWith(color: context.theme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 94.sp),
        GetBuilder<AuthController>(
          builder: (AuthController controller) => PrimaryButton(
            text: 'sign_in',
            isLoading: controller.isLoading,
            onPressed: () async => await _submit(controller),
          ),
        ),
        SizedBox(height: 24.sp),
        const AuthSocialDivider(),
        SizedBox(height: 22.sp),
        const SocialLogin(),
      ],
    );
  }

  Future<void> _submit(AuthController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bool loggedIn = await controller.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (loggedIn) {
      await AppNav.goToHomePage();
      return;
    }
    if (controller.loginNeedsEmailVerification) {
      await AppNav.push(const OtpScreen(flow: OtpFlow.accountVerification));
    }
  }
}
