import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderStatusFilterTabs extends StatelessWidget {
  const OrderStatusFilterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (OrdersController controller) {
        return AppFilterTabs<AssignedOrderStatus>(
          keyPrefix: 'orders_filter',
          items: AssignedOrderStatus.values
              .map(
                (AssignedOrderStatus status) => AppFilterTabItem<AssignedOrderStatus>(
                  value: status,
                  labelKey: status.labelKey,
                  keyId: status.name,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedStatus,
          onChanged: controller.selectStatus,
        );
      },
    );
  }
}
