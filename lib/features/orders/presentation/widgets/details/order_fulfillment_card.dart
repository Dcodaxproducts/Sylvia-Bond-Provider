import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderFulfillmentCard extends StatelessWidget {
  final OrderDetailsModel details;

  const OrderFulfillmentCard({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    final AssignedOrderStatus? initialStatus = AssignedOrderStatus.actionStatuses.contains(details.status)
        ? details.status
        : null;

    return Container(
      key: const ValueKey<String>('order_fulfillment_card'),
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'manage_fulfillment'.tr,
            style: context.font14.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 10.sp),
          DropdownButtonFormField<AssignedOrderStatus>(
            key: const ValueKey<String>('order_status_dropdown'),
            initialValue: initialStatus,
            isExpanded: true,
            hint: Text(
              '${'update_status'.tr}: ${details.status.labelKey.tr}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font14.copyWith(fontWeight: FontWeight.w400),
            ),
            icon: Icon(Iconsax.arrow_down_1, color: const Color(0xFF64748B), size: 20.sp),
            dropdownColor: context.theme.cardColor,
            style: context.font14.copyWith(
              color: context.theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
              enabledBorder: OutlineInputBorder(borderRadius: AppRadius.r12, borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.r12,
                borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
              ),
            ),
            selectedItemBuilder: (BuildContext context) {
              return AssignedOrderStatus.actionStatuses
                  .map(
                    (AssignedOrderStatus status) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '${'update_status'.tr}: ${status.labelKey.tr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font14.copyWith(fontWeight: FontWeight.w400),
                      ),
                    ),
                  )
                  .toList(growable: false);
            },
            items: AssignedOrderStatus.actionStatuses
                .map(
                  (AssignedOrderStatus status) => DropdownMenuItem<AssignedOrderStatus>(
                    value: status,
                    child: Text(
                      status.labelKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font14.copyWith(fontWeight: FontWeight.w400),
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (AssignedOrderStatus? status) {
              if (status == null) {
                return;
              }

              OrdersController.find.updateOrderStatus(idKey: details.idKey, status: status);
            },
          ),
        ],
      ),
    );
  }
}
