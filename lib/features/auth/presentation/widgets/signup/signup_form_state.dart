import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupFormState {
  final GlobalKey<FormState> accountFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> businessFormKey = GlobalKey<FormState>();

  final ValueNotifier<String> selectedFulfillment = ValueNotifier<String>('delivery_only');

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController contactNumberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController taxIdController = TextEditingController();
  final TextEditingController businessAddressController = TextEditingController();

  bool validateStep(int step) {
    return switch (step) {
      1 => accountFormKey.currentState?.validate() ?? false,
      2 => businessFormKey.currentState?.validate() ?? false,
      _ => true,
    };
  }

  RegisterRequestModel toRequest({required String businessCategoryId}) {
    return RegisterRequestModel(
      email: emailController.text.trim(),
      password: passwordController.text,
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      businessName: businessNameController.text.trim(),
      businessCategoryId: businessCategoryId,
      businessAddress: businessAddressController.text.trim(),
      phone: contactNumberController.text.trim(),
      taxId: taxIdController.text.trim(),
      fulfillmentMethods: _fulfillmentMethods,
    );
  }

  void dispose() {
    selectedFulfillment.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    contactNumberController.dispose();
    passwordController.dispose();
    businessNameController.dispose();
    taxIdController.dispose();
    businessAddressController.dispose();
  }

  List<String> get _fulfillmentMethods {
    return switch (selectedFulfillment.value) {
      'pickup_only' => const <String>['PICKUP'],
      'both_methods' => const <String>['PICKUP', 'DELIVERY'],
      _ => const <String>['DELIVERY'],
    };
  }
}
