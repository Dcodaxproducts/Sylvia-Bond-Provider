import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/actions/order_reject_reason_sheet.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderActionSheet extends StatefulWidget {
  final String orderIdKey;
  final AssignedOrderStatus status;

  const OrderActionSheet._({required this.orderIdKey, required this.status});

  static Future<T?> show<T>({required String orderIdKey, required AssignedOrderStatus status}) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      builder: (_) => OrderActionSheet._(orderIdKey: orderIdKey, status: status),
    );
  }

  @override
  State<OrderActionSheet> createState() => _OrderActionSheetState();
}

class _OrderActionSheetState extends State<OrderActionSheet> {
  final TextEditingController _carrierController = TextEditingController();
  final TextEditingController _trackingController = TextEditingController();
  final TextEditingController _estimatedDeliveryController = TextEditingController();
  final TextEditingController _dispatchController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _carrierFocus = FocusNode();
  final FocusNode _trackingFocus = FocusNode();
  final FocusNode _estimatedDeliveryFocus = FocusNode();
  final FocusNode _dispatchFocus = FocusNode();
  final FocusNode _noteFocus = FocusNode();
  final ValueNotifier<AssignedOrderStatus> _status = ValueNotifier<AssignedOrderStatus>(
    AssignedOrderStatus.processing,
  );
  final ValueNotifier<bool> _notifyCustomer = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _status.value =
        widget.status == AssignedOrderStatus.pending ||
            !AssignedOrderStatus.actionStatuses.contains(widget.status)
        ? AssignedOrderStatus.processing
        : widget.status;
  }

  @override
  void dispose() {
    _carrierController.dispose();
    _trackingController.dispose();
    _estimatedDeliveryController.dispose();
    _dispatchController.dispose();
    _noteController.dispose();
    _carrierFocus.dispose();
    _trackingFocus.dispose();
    _estimatedDeliveryFocus.dispose();
    _dispatchFocus.dispose();
    _noteFocus.dispose();
    _status.dispose();
    _notifyCustomer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        key: const ValueKey<String>('order_action_sheet'),
        padding: AppPadding.p16.copyWith(bottom: MediaQuery.viewInsetsOf(context).bottom + 16.sp),
        child: GetBuilder<OrdersController>(
          builder: (OrdersController controller) {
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
                  Text('order_actions'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
                  SizedBox(height: 6.sp),
                  Text(widget.orderIdKey.tr, style: context.font14.copyWith(color: context.theme.hintColor)),
                  SizedBox(height: 18.sp),
                  if (widget.status == AssignedOrderStatus.pending) ...<Widget>[
                    PrimaryButton(
                      key: const ValueKey<String>('order_action_accept_button'),
                      text: 'accept_order',
                      isLoading: controller.isRunningOrderAction,
                      onPressed: () async => _closeIfSuccess(await controller.acceptOrder(widget.orderIdKey)),
                    ),
                    SizedBox(height: 10.sp),
                    PrimaryOutlineButton(
                      key: const ValueKey<String>('order_action_reject_button'),
                      text: 'reject_order'.tr,
                      onPressed: _openRejectSheet,
                    ),
                    SizedBox(height: 18.sp),
                  ],
                  ValueListenableBuilder<AssignedOrderStatus>(
                    valueListenable: _status,
                    builder: (BuildContext context, AssignedOrderStatus status, Widget? child) {
                      return DropdownButtonFormField<AssignedOrderStatus>(
                        key: const ValueKey<String>('order_action_status_dropdown'),
                        initialValue: status,
                        dropdownColor: context.theme.cardColor,
                        decoration: InputDecoration(labelText: 'update_status'.tr),
                        items: AssignedOrderStatus.actionStatuses
                            .map(
                              (AssignedOrderStatus item) => DropdownMenuItem<AssignedOrderStatus>(
                                value: item,
                                child: Text(item.labelKey.tr),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (AssignedOrderStatus? value) {
                          if (value != null) _status.value = value;
                        },
                      );
                    },
                  ),
                  SizedBox(height: 12.sp),
                  CustomTextField(
                    controller: _carrierController,
                    focusNode: _carrierFocus,
                    labelText: 'carrier'.tr,
                    hintText: 'carrier_hint'.tr,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _trackingFocus.requestFocus(),
                  ),
                  CustomTextField(
                    controller: _trackingController,
                    focusNode: _trackingFocus,
                    labelText: 'tracking_number'.tr,
                    hintText: 'tracking_number_hint'.tr,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _estimatedDeliveryFocus.requestFocus(),
                  ),
                  CustomTextField(
                    controller: _estimatedDeliveryController,
                    focusNode: _estimatedDeliveryFocus,
                    labelText: 'estimated_delivery'.tr,
                    hintText: 'estimated_delivery_hint'.tr,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _dispatchFocus.requestFocus(),
                  ),
                  CustomTextField(
                    controller: _dispatchController,
                    focusNode: _dispatchFocus,
                    labelText: 'dispatch_date'.tr,
                    hintText: 'dispatch_date_hint'.tr,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _noteFocus.requestFocus(),
                  ),
                  CustomTextField(
                    controller: _noteController,
                    focusNode: _noteFocus,
                    labelText: 'note'.tr,
                    hintText: 'order_note_hint'.tr,
                    textInputAction: TextInputAction.done,
                  ),
                  SizedBox(height: 4.sp),
                  ValueListenableBuilder<bool>(
                    valueListenable: _notifyCustomer,
                    builder: (BuildContext context, bool value, Widget? child) {
                      return SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: value,
                        title: Text('notify_customer'.tr, style: context.font14),
                        onChanged: (bool next) => _notifyCustomer.value = next,
                      );
                    },
                  ),
                  SizedBox(height: 12.sp),
                  PrimaryButton(
                    key: const ValueKey<String>('order_action_update_button'),
                    text: 'save',
                    isLoading: controller.isRunningOrderAction,
                    onPressed: _submitFulfillment,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitFulfillment() async {
    FocusScope.of(context).unfocus();
    final bool success = await OrdersController.find.fulfillOrder(
      idKey: widget.orderIdKey,
      status: _status.value,
      note: _noteController.text.trim(),
      carrier: _carrierController.text.trim(),
      trackingNumber: _trackingController.text.trim(),
      estimatedDeliveryAt: _estimatedDeliveryController.text.trim(),
      dispatchAt: _dispatchController.text.trim(),
      notifyCustomer: _notifyCustomer.value,
    );
    _closeIfSuccess(success);
  }

  void _openRejectSheet() {
    AppNav.back();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      OrderRejectReasonSheet.show(orderIdKey: widget.orderIdKey);
    });
  }

  void _closeIfSuccess(bool success) {
    if (success) {
      AppNav.back();
    }
  }
}
