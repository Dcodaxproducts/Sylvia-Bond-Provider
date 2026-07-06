import 'dart:async';

import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_result_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/payout_method_tile.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RequestPayoutForm extends StatefulWidget {
  const RequestPayoutForm({super.key});

  @override
  State<RequestPayoutForm> createState() => _RequestPayoutFormState();
}

class _RequestPayoutFormState extends State<RequestPayoutForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  Timer? _previewDebounce;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_previewAmount);
  }

  @override
  void dispose() {
    _previewDebounce?.cancel();
    _amountController.removeListener(_previewAmount);
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      final bool requested = await PayoutsController.find.requestPayout(_amountController.text);
      if (requested) {
        AppNav.push(const PayoutResultScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        final String previewAmount = controller.payoutPreview?.amount ?? r'$0.00';
        final String previewFee = controller.payoutPreview?.processingFee ?? r'$0.00';
        final String previewTotal = controller.payoutPreview?.totalToReceive ?? r'$0.00';
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('destination'.tr, style: context.font14.copyWith(color: context.theme.hintColor)),
              SizedBox(height: 10.sp),
              PayoutMethodTile(method: controller.selectedMethod, selected: true),
              SizedBox(height: 20.sp),
              CustomTextField(
                controller: _amountController,
                labelText: 'withdrawal_amount'.tr,
                hintText: 'amount_hint'.tr,
                prefixIcon: Iconsax.dollar_circle,
                keyboardType: TextInputType.number,
                validator: _required,
              ),
              SizedBox(height: 8.sp),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'available_balance'.tr,
                          style: context.font14.copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 2.sp),
                        Text(
                          controller.data.availableForPayout,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.font14.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        _amountController.text = controller.data.availableForPayout.replaceAll('\$', ''),
                    child: Text(
                      'use_max'.tr,
                      style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.sp),
              PayoutOutlinedCard(
                backgroundColor: const Color(0xFFF8FAFC),
                borderColor: const Color(0xFFEFF3F7),
                padding: AppPadding.p16,
                child: Column(
                  children: <Widget>[
                    _AmountRow(labelKey: 'payout_amount', value: previewAmount),
                    SizedBox(height: 10.sp),
                    _AmountRow(labelKey: 'processing_fee', value: previewFee),
                    SizedBox(height: 12.sp),
                    Divider(color: context.theme.dividerColor, height: 1.sp),
                    SizedBox(height: 12.sp),
                    _AmountRow(labelKey: 'total_to_receive', value: previewTotal, highlight: true),
                    if (controller.isPreviewLoading) ...<Widget>[
                      SizedBox(height: 10.sp),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 16.sp),
              Container(
                padding: AppPadding.p16,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: AppRadius.r16,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
                ),
                child: Text(
                  'payout_processing_note'.tr,
                  style: context.font12.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ),
              SizedBox(height: 24.sp),
              SizedBox(
                width: double.infinity,
                height: 54.sp,
                child: PrimaryButton(
                  text: 'request_payout',
                  isLoading: controller.isRequestingPayout,
                  onPressed: controller.hasPayoutMethods ? _submit : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'field_required'.tr;
    }
    return null;
  }

  void _previewAmount() {
    _previewDebounce?.cancel();
    final String amount = _amountController.text;
    if (amount.trim().isEmpty) {
      PayoutsController.find.clearPayoutPreview();
      return;
    }
    _previewDebounce = Timer(const Duration(milliseconds: 350), () {
      PayoutsController.find.previewPayoutAmount(amount);
    });
  }
}

class _AmountRow extends StatelessWidget {
  final String labelKey;
  final String value;
  final bool highlight;

  const _AmountRow({required this.labelKey, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            labelKey.tr,
            style: context.font12.copyWith(
              color: highlight ? context.theme.textTheme.bodyMedium?.color : context.theme.hintColor,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: context.font14.copyWith(
            color: highlight ? AppColors.primary : context.theme.hintColor,
            fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
