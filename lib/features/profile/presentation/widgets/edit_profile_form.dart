import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EditProfileForm extends StatefulWidget {
  final ProfileModel profile;

  const EditProfileForm({required this.profile, super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final FocusNode _firstNameFocus;
  late final FocusNode _lastNameFocus;
  late final FocusNode _phoneFocus;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.profile.firstName);
    _lastNameController = TextEditingController(text: widget.profile.lastName);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _firstNameFocus = FocusNode();
    _lastNameFocus = FocusNode();
    _phoneFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant EditProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile == widget.profile) return;
    _firstNameController.text = widget.profile.firstName;
    _lastNameController.text = widget.profile.lastName;
    _phoneController.text = widget.profile.phone;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final bool saved = await ProfileController.find.updateProfile(
      request: ProfileRequestModel(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: _phoneController.text.trim(),
        avatarUrl: widget.profile.avatarUrl,
      ),
    );
    if (saved) AppNav.back();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppPadding.screen.copyWith(top: 0, bottom: 24.sp),
        children: <Widget>[
          CustomTextField(
            fieldKey: const ValueKey<String>('edit_profile_first_name_field'),
            controller: _firstNameController,
            labelText: 'first_name'.tr,
            prefixIcon: Iconsax.user,
            focusNode: _firstNameFocus,
            textInputAction: TextInputAction.next,
            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'first_name'),
            onSubmitted: (_) => _lastNameFocus.requestFocus(),
          ),
          CustomTextField(
            fieldKey: const ValueKey<String>('edit_profile_last_name_field'),
            controller: _lastNameController,
            labelText: 'last_name'.tr,
            prefixIcon: Iconsax.user,
            focusNode: _lastNameFocus,
            textInputAction: TextInputAction.next,
            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'last_name'),
            onSubmitted: (_) => _phoneFocus.requestFocus(),
          ),
          CustomTextField(
            fieldKey: const ValueKey<String>('edit_profile_phone_field'),
            controller: _phoneController,
            labelText: 'phone_number'.tr,
            hintText: 'phone_number_hint'.tr,
            prefixIcon: Iconsax.call,
            focusNode: _phoneFocus,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'phone_number'),
            onSubmitted: (_) => _submit(),
          ),
          SizedBox(height: 24.sp),
          SizedBox(
            key: const ValueKey<String>('edit_profile_submit_button'),
            width: double.infinity,
            height: 50.sp,
            child: GetBuilder<ProfileController>(
              autoRemove: false,
              builder: (ProfileController controller) {
                return PrimaryButton(
                  text: 'save_changes',
                  isLoading: controller.isSaving,
                  onPressed: _submit,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
