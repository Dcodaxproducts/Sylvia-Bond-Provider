import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodMetadataForm extends StatefulWidget {
  final PayoutMethodModel method;

  const PayoutMethodMetadataForm({required this.method, super.key});

  @override
  State<PayoutMethodMetadataForm> createState() => _PayoutMethodMetadataFormState();
}

class _PayoutMethodMetadataFormState extends State<PayoutMethodMetadataForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _accountHolderController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final FocusNode _accountHolderFocus = FocusNode();
  final FocusNode _bankNameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant PayoutMethodMetadataForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.method.id != widget.method.id) {
      _syncControllers();
    }
  }

  @override
  void dispose() {
    _accountHolderController.dispose();
    _bankNameController.dispose();
    _accountHolderFocus.dispose();
    _bankNameFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await PayoutsController.find.updateSavedPayoutMethod(
      id: widget.method.id,
      accountHolderName: _accountHolderController.text.trim(),
      bankName: _bankNameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PayoutOutlinedCard(
      padding: AppPadding.p16,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('edit'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: 8.sp),
            Text(
              'metadata_only_notice'.tr,
              style: context.font12.copyWith(color: context.theme.hintColor, height: 1.35),
            ),
            SizedBox(height: 12.sp),
            CustomTextField(
              fieldKey: const ValueKey<String>('payout_method_account_holder_field'),
              controller: _accountHolderController,
              focusNode: _accountHolderFocus,
              labelText: 'account_holder'.tr,
              hintText: 'john_smith_hint'.tr,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _bankNameFocus.requestFocus(),
              validator: _required,
            ),
            CustomTextField(
              fieldKey: const ValueKey<String>('payout_method_bank_name_field'),
              controller: _bankNameController,
              focusNode: _bankNameFocus,
              labelText: 'bank_name'.tr,
              hintText: 'bank_name'.tr,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              validator: _required,
            ),
            SizedBox(height: 14.sp),
            SizedBox(
              width: double.infinity,
              height: 48.sp,
              child: GetBuilder<PayoutsController>(
                builder: (PayoutsController controller) {
                  return PrimaryButton(
                    key: const ValueKey<String>('payout_method_save_metadata_button'),
                    text: 'save',
                    isLoading: controller.isPayoutMethodActionLoading,
                    onPressed: widget.method.id.isEmpty ? null : _save,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _syncControllers() {
    _accountHolderController.text = widget.method.accountHolderName;
    _bankNameController.text = widget.method.bankNameKey.tr;
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'field_required'.tr;
    }
    return null;
  }
}
