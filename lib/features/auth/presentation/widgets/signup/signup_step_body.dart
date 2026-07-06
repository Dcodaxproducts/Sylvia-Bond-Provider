import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_account_step.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_business_step.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_form_state.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/signup/signup_fulfillment_step.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupStepBody extends StatelessWidget {
  final int step;
  final SignupFormState formState;

  const SignupStepBody({required this.step, required this.formState, super.key});

  @override
  Widget build(BuildContext context) {
    return switch (step) {
      1 => Form(
        key: formState.accountFormKey,
        child: SignupAccountStep(formState: formState),
      ),
      2 => Form(
        key: formState.businessFormKey,
        child: SignupBusinessStep(formState: formState),
      ),
      _ => SignupFulfillmentStep(formState: formState),
    };
  }
}
