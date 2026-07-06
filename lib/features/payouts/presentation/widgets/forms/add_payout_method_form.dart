import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AddPayoutMethodForm extends StatefulWidget {
  const AddPayoutMethodForm({super.key});

  @override
  State<AddPayoutMethodForm> createState() => _AddPayoutMethodFormState();
}

class _AddPayoutMethodFormState extends State<AddPayoutMethodForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _routingController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _countryController = TextEditingController(text: 'US');
  final TextEditingController _currencyController = TextEditingController(text: 'USD');
  final ValueNotifier<PayoutBankAccountType> _accountType = ValueNotifier<PayoutBankAccountType>(
    PayoutBankAccountType.checking,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _bankNameController.dispose();
    _routingController.dispose();
    _accountController.dispose();
    _countryController.dispose();
    _currencyController.dispose();
    _accountType.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final PayoutBankAccountType accountType = _accountType.value;
    final bool created = await PayoutsController.find.createBankAccount(
      BankAccountRequestModel(
        accountHolderName: _nameController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountType: accountType.apiValue,
        country: _countryController.text.trim().toUpperCase(),
        currency: _currencyController.text.trim().toUpperCase(),
        routingNumber: _routingController.text.trim(),
        accountNumber: _accountController.text.trim(),
      ),
    );

    if (created) {
      AppNav.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CustomTextField(
            controller: _nameController,
            labelText: 'account_holder_name'.tr,
            hintText: 'john_smith_hint'.tr,
            prefixIcon: Iconsax.user,
            validator: _required,
          ),
          CustomTextField(
            controller: _bankNameController,
            labelText: 'bank_name'.tr,
            hintText: 'bank_name_hint'.tr,
            prefixIcon: Iconsax.bank,
            validator: _required,
          ),
          _AccountTypeDropdown(accountType: _accountType),
          CustomTextField(
            controller: _routingController,
            labelText: 'routing_number'.tr,
            hintText: 'routing_number_hint'.tr,
            prefixIcon: Iconsax.bank,
            keyboardType: TextInputType.number,
            validator: _required,
          ),
          CustomTextField(
            controller: _accountController,
            labelText: 'account_number'.tr,
            hintText: 'account_number_hint'.tr,
            prefixIcon: Iconsax.card,
            keyboardType: TextInputType.number,
            validator: _required,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: CustomTextField(
                  controller: _countryController,
                  labelText: 'country'.tr,
                  hintText: 'country_hint'.tr,
                  prefixIcon: Iconsax.flag,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: CustomTextField(
                  controller: _currencyController,
                  labelText: 'currency'.tr,
                  hintText: 'currency_hint'.tr,
                  prefixIcon: Iconsax.money,
                  textInputAction: TextInputAction.done,
                  validator: _required,
                ),
              ),
            ],
          ),
          SizedBox(height: 18.sp),
          Container(
            padding: AppPadding.p16,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: AppRadius.r16,
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Iconsax.shield_tick, color: const Color(0xFF2563EB), size: 22.sp),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Text(
                    'security_guaranteed_body'.tr,
                    style: context.font12.copyWith(
                      color: const Color(0xFF334155),
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.sp),
          GetBuilder<PayoutsController>(
            builder: (PayoutsController controller) {
              return SizedBox(
                width: double.infinity,
                height: 54.sp,
                child: PrimaryButton(
                  text: 'link_bank_account',
                  isLoading: controller.isSavingPayoutMethod,
                  onPressed: _submit,
                ),
              );
            },
          ),
          SizedBox(height: 10.sp),
          Center(
            child: Text(
              'secure_checkout_powered'.tr,
              style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'field_required'.tr;
    }
    return null;
  }
}

class _AccountTypeDropdown extends StatelessWidget {
  final ValueNotifier<PayoutBankAccountType> accountType;

  const _AccountTypeDropdown({required this.accountType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 12.sp),
      child: ValueListenableBuilder<PayoutBankAccountType>(
        valueListenable: accountType,
        builder: (BuildContext context, PayoutBankAccountType selectedType, Widget? child) {
          final InputDecorationThemeData inputTheme = context.theme.inputDecorationTheme;
          final InputBorder enabledBorder =
              inputTheme.enabledBorder ??
              OutlineInputBorder(
                borderRadius: AppRadius.r16,
                borderSide: BorderSide(color: context.theme.dividerColor, width: 1.sp),
              );
          final InputBorder focusedBorder =
              inputTheme.focusedBorder ??
              OutlineInputBorder(
                borderRadius: AppRadius.r16,
                borderSide: BorderSide(color: AppColors.primary, width: 1.sp),
              );
          final InputBorder errorBorder =
              inputTheme.errorBorder ??
              OutlineInputBorder(
                borderRadius: AppRadius.r16,
                borderSide: BorderSide(color: context.theme.colorScheme.error, width: 1.sp),
              );

          return DropdownButtonFormField<PayoutBankAccountType>(
            key: const ValueKey<String>('payout_account_type_dropdown'),
            initialValue: selectedType,
            icon: Icon(Iconsax.arrow_down_1, color: context.theme.hintColor, size: 20.sp),
            dropdownColor: context.theme.cardColor,
            style: context.font14.copyWith(
              color: context.theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              labelText: 'account_type'.tr,
              prefixIcon: Icon(Iconsax.wallet_2, size: 20.sp, color: context.theme.colorScheme.secondary),
              filled: true,
              fillColor: inputTheme.fillColor,
              contentPadding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
              border: enabledBorder,
              enabledBorder: enabledBorder,
              disabledBorder: inputTheme.disabledBorder ?? enabledBorder,
              focusedBorder: focusedBorder,
              errorBorder: errorBorder,
              focusedErrorBorder: inputTheme.focusedErrorBorder ?? errorBorder,
            ),
            items: PayoutBankAccountType.values
                .map(
                  (PayoutBankAccountType type) => DropdownMenuItem<PayoutBankAccountType>(
                    value: type,
                    child: Text(
                      type.labelKey.tr,
                      style: context.font14.copyWith(fontWeight: FontWeight.w400),
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (PayoutBankAccountType? type) {
              if (type == null) {
                return;
              }
              accountType.value = type;
            },
          );
        },
      ),
    );
  }
}
