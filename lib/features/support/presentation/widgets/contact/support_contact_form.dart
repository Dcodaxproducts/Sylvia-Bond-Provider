import 'package:sylvia_bond_provider/features/support/presentation/controller/support_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SupportContactForm extends StatefulWidget {
  const SupportContactForm({super.key});

  @override
  State<SupportContactForm> createState() => _SupportContactFormState();
}

class _SupportContactFormState extends State<SupportContactForm> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    await SupportController.find.openEmailDraft(
      subject: _subjectController.text,
      message: _messageController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('subject'.tr, style: context.font12.copyWith(fontWeight: FontWeight.w500)),
          SizedBox(height: 8.sp),
          CustomTextField(
            controller: _subjectController,
            hintText: 'subject_hint'.tr,
            validator: (String? value) => AppFormValidator.required(value),
          ),
          SizedBox(height: 16.sp),
          Text('message'.tr, style: context.font12.copyWith(fontWeight: FontWeight.w500)),
          SizedBox(height: 8.sp),
          CustomTextField(
            controller: _messageController,
            hintText: 'message_hint'.tr,
            maxLines: 4,
            validator: (String? value) => AppFormValidator.required(value),
          ),
          SizedBox(height: 20.sp),
          SizedBox(
            width: double.infinity,
            height: 50.sp,
            child: GetBuilder<SupportController>(
              builder: (SupportController controller) =>
                  PrimaryButton(text: 'send_message', isLoading: controller.isLaunching, onPressed: _submit),
            ),
          ),
        ],
      ),
    );
  }
}
