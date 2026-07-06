import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderRejectReasonSheet extends StatefulWidget {
  final String orderIdKey;

  const OrderRejectReasonSheet._({required this.orderIdKey});

  static Future<T?> show<T>({required String orderIdKey}) {
    OrdersController.find.loadRejectReasons();
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      builder: (_) => OrderRejectReasonSheet._(orderIdKey: orderIdKey),
    );
  }

  @override
  State<OrderRejectReasonSheet> createState() => _OrderRejectReasonSheetState();
}

class _OrderRejectReasonSheetState extends State<OrderRejectReasonSheet> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  final ValueNotifier<OrderRejectReasonModel?> _selectedReason = ValueNotifier<OrderRejectReasonModel?>(null);

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    _selectedReason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        key: const ValueKey<String>('order_reject_reason_sheet'),
        padding: AppPadding.p16.copyWith(bottom: MediaQuery.viewInsetsOf(context).bottom + 16.sp),
        child: GetBuilder<OrdersController>(
          builder: (OrdersController controller) {
            final List<OrderRejectReasonModel> reasons = controller.rejectReasons.isEmpty
                ? const <OrderRejectReasonModel>[OrderRejectReasonModel(key: 'OTHER', label: 'Other')]
                : controller.rejectReasons;

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 40.sp,
                      height: 5.sp,
                      decoration: BoxDecoration(
                        color: context.theme.dividerColor,
                        borderRadius: AppRadius.r4,
                      ),
                    ),
                  ),
                  SizedBox(height: 18.sp),
                  Text('reject_order'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 6.sp),
                  Text(
                    'reject_order_subtitle'.tr,
                    style: context.font14.copyWith(color: context.theme.hintColor),
                  ),
                  SizedBox(height: 16.sp),
                  if (controller.isLoadingRejectReasons)
                    const Loading(size: 22)
                  else
                    ValueListenableBuilder<OrderRejectReasonModel?>(
                      valueListenable: _selectedReason,
                      builder: (BuildContext context, OrderRejectReasonModel? selected, Widget? child) {
                        return Column(
                          children: reasons
                              .map(
                                (OrderRejectReasonModel reason) => RadioListTile<OrderRejectReasonModel>(
                                  key: ValueKey<String>('order_reject_reason_${reason.key}'),
                                  value: reason,
                                  groupValue: selected,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(reason.label, style: context.font14),
                                  onChanged: (OrderRejectReasonModel? value) => _selectedReason.value = value,
                                ),
                              )
                              .toList(growable: false),
                        );
                      },
                    ),
                  CustomTextField(
                    controller: _commentController,
                    focusNode: _commentFocus,
                    labelText: 'comment'.tr,
                    hintText: 'reject_comment_hint'.tr,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  SizedBox(height: 12.sp),
                  ValueListenableBuilder<OrderRejectReasonModel?>(
                    valueListenable: _selectedReason,
                    builder: (BuildContext context, OrderRejectReasonModel? selected, Widget? child) {
                      return PrimaryButton(
                        key: const ValueKey<String>('order_reject_submit_button'),
                        text: 'reject_order',
                        isLoading: controller.isRunningOrderAction,
                        onPressed: selected == null ? null : _submit,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final OrderRejectReasonModel? reason = _selectedReason.value;
    if (reason == null) return;

    final bool success = await OrdersController.find.rejectOrder(
      idKey: widget.orderIdKey,
      reason: reason,
      comment: _commentController.text.trim(),
    );
    if (success) {
      AppNav.back();
    }
  }
}
