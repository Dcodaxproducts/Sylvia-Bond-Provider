import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_back_button.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_bottom_actions.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_form_state.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_progress.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_step_body.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final ValueNotifier<int> _currentStep = ValueNotifier<int>(1);
  final SignupFormState _formState = SignupFormState();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
      CategoryController.find.loadBusinessCategories();
    });
  }

  @override
  void dispose() {
    _currentStep.dispose();
    _formState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 64.sp,
        leading: Padding(
          padding: EdgeInsetsDirectional.only(start: 16.sp),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ValueListenableBuilder<int>(
              valueListenable: _currentStep,
              builder: (BuildContext context, int step, Widget? child) {
                return AuthBackButton(onPressed: () async => await _handleBack(step));
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Padding(
              key: const ValueKey<String>('signup_fixed_header'),
              padding: AppPadding.only(left: 24, top: 8, right: 24, bottom: 20),
              child: ValueListenableBuilder<int>(
                valueListenable: _currentStep,
                builder: (BuildContext context, int step, Widget? child) {
                  return SignupProgress(currentStep: step, titleKey: _stepTitleKey(step));
                },
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey<String>('signup_step_scroll'),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: AppPadding.only(left: 24, right: 24, bottom: 24),
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentStep,
                  builder: (BuildContext context, int step, Widget? child) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: SignupStepBody(key: ValueKey<int>(step), step: step, formState: _formState),
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: AppPadding.only(left: 24, top: 12, right: 24, bottom: 16),
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentStep,
                  builder: (BuildContext context, int step, Widget? child) {
                    return GetBuilder<AuthController>(
                      builder: (AuthController controller) => SignupBottomActions(
                        step: step,
                        isLoading: step == 3 && controller.isLoading,
                        onPrimary: () async => await _handlePrimaryAction(step, controller),
                        onSignIn: () => AppNav.pushReplacement(const LoginScreen()),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stepTitleKey(int step) {
    return switch (step) {
      1 => 'provider_signup_account_info',
      2 => 'business_information',
      _ => 'fulfillment_setup',
    };
  }

  Future<void> _handlePrimaryAction(int step, AuthController controller) async {
    if (!_formState.validateStep(step)) return;

    if (step < 3) {
      _currentStep.value = step + 1;
      return;
    }

    final bool registered = await controller.register(
      _formState.toRequest(businessCategoryId: CategoryController.find.selectedBusinessCategoryId),
    );
    if (!registered) return;
    await AppNav.goToHomePage();
  }

  Future<void> _handleBack(int step) async {
    if (step > 1) {
      _currentStep.value = step - 1;
      return;
    }

    await AppNav.pushReplacement(const LoginScreen());
  }
}
