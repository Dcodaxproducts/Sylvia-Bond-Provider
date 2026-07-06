import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/view/order_details_screen.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/actions/order_action_sheet.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/order_item_avatar_row.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/order_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AssignedOrderCard extends StatelessWidget {
  final AssignedOrderModel order;

  const AssignedOrderCard({required this.order, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('assigned_order_${order.idKey}'),
      padding: AppPadding.card,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12.sp,
                      runSpacing: 6.sp,
                      children: <Widget>[
                        Text(order.idKey.tr, style: context.font18.copyWith(fontWeight: FontWeight.w700)),
                        OrderStatusBadge(status: order.status),
                      ],
                    ),
                    SizedBox(height: 6.sp),
                    Text(
                      order.metaKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font14.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.sp),
              Text(
                order.amount,
                style: context.font18.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          Divider(height: 1.sp, color: context.theme.dividerColor.withValues(alpha: 0.50)),
          SizedBox(height: 14.sp),
          Row(
            children: <Widget>[
              Expanded(
                child: OrderItemAvatarRow(
                  imageUrls: order.imageUrls,
                  extraItemsCount: order.extraItemsCount,
                  primaryItemKey: order.primaryItemKey,
                ),
              ),
              SizedBox(width: 12.sp),
              SizedBox(
                width: order.status == AssignedOrderStatus.pending ? 123.sp : 112.sp,
                height: 43.sp,
                child: _OrderAction(order: order),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderAction extends StatelessWidget {
  final AssignedOrderModel order;

  const _OrderAction({required this.order});

  @override
  Widget build(BuildContext context) {
    if (order.status == AssignedOrderStatus.pending) {
      return PrimaryButton(
        text: 'process_arrow',
        style: ButtonStyle(
          fixedSize: WidgetStatePropertyAll(Size(123.sp, 43.sp)),
          minimumSize: WidgetStatePropertyAll(Size(123.sp, 43.sp)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: const WidgetStatePropertyAll(AppColors.primary),
          foregroundColor: WidgetStatePropertyAll(context.theme.colorScheme.onPrimary),
          shape: WidgetStatePropertyAll(AppRadius.r100Shape),
        ),
        textStyle: context.font16.copyWith(
          color: context.theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        onPressed: () => OrderActionSheet.show(orderIdKey: order.idKey, status: order.status),
      );
    }

    return TextButton(
      onPressed: () => AppNav.push(OrderDetailsScreen(orderIdKey: order.idKey)),
      style: ButtonStyle(
        fixedSize: WidgetStatePropertyAll(Size(112.sp, 43.sp)),
        minimumSize: WidgetStatePropertyAll(Size(112.sp, 43.sp)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: const WidgetStatePropertyAll(Color(0xFFF1F5F9)),
        foregroundColor: WidgetStatePropertyAll(context.theme.textTheme.bodyMedium?.color),
        shape: WidgetStatePropertyAll(AppRadius.r100Shape),
      ),
      child: Text(
        'details'.tr,
        style: context.font16.copyWith(
          color: context.theme.textTheme.bodyMedium?.color,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
