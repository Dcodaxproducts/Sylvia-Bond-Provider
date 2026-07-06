import 'package:sylvia_bond_provider/features/orders/data/enum/order_checklist_field.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderChecklistCard extends StatelessWidget {
  final OrderDetailsModel details;

  const OrderChecklistCard({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (OrdersController controller) {
        final OrderChecklistModel? checklist = controller.selectedChecklist;
        if (checklist == null && controller.isChecklistLoading) {
          return const SkeletonBox(key: ValueKey<String>('order_checklist_loading'), height: 180);
        }
        if (checklist == null && controller.hasLoadedChecklist) {
          return Container(
            key: const ValueKey<String>('order_checklist_error'),
            decoration: BoxDecoration(
              color: context.theme.cardColor,
              borderRadius: AppRadius.r16,
              border: Border.all(color: context.theme.dividerColor),
            ),
            child: ErrorStateWidget(
              message: 'order_checklist_unavailable',
              onRetry: () {
                final String apiId = details.id.isNotEmpty ? details.id : details.idKey;
                OrdersController.find.loadChecklist(apiId);
              },
            ),
          );
        }
        if (checklist == null) {
          return const SizedBox.shrink();
        }

        return Container(
          key: const ValueKey<String>('order_checklist_card'),
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('fulfillment_checklist'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
              SizedBox(height: 10.sp),
              for (final OrderChecklistField field in OrderChecklistField.values)
                _OrderChecklistTile(
                  field: field,
                  details: details,
                  value: _valueFor(checklist, field),
                  enabled: !controller.isChecklistUpdating,
                ),
            ],
          ),
        );
      },
    );
  }

  bool _valueFor(OrderChecklistModel checklist, OrderChecklistField field) {
    return switch (field) {
      OrderChecklistField.itemsPacked => checklist.itemsPacked ?? false,
      OrderChecklistField.giftMessageAttached => checklist.giftMessageAttached ?? false,
      OrderChecklistField.addressVerified => checklist.addressVerified ?? false,
      OrderChecklistField.customerContactChecked => checklist.customerContactChecked ?? false,
      OrderChecklistField.readyForCourier => checklist.readyForCourier ?? false,
    };
  }
}

class _OrderChecklistTile extends StatelessWidget {
  final OrderChecklistField field;
  final OrderDetailsModel details;
  final bool value;
  final bool enabled;

  const _OrderChecklistTile({
    required this.field,
    required this.details,
    required this.value,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      key: ValueKey<String>('order_checklist_${field.apiKey}'),
      value: value,
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(field.labelKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w400)),
      onChanged: enabled
          ? (bool? next) {
              if (next == null) return;
              final String apiId = details.id.isNotEmpty ? details.id : details.idKey;
              OrdersController.find.updateChecklistItem(id: apiId, field: field, value: next);
            }
          : null,
    );
  }
}
