import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/assigned_order_card.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/order_status_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/orders_summary_grid.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AssignedOrdersListView extends StatelessWidget {
  const AssignedOrdersListView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (OrdersController controller) {
        if (controller.isInitialLoading) {
          return ScreenInitialShimmer(
            key: const ValueKey<String>('orders_initial_shimmer'),
            padding: AppPadding.screen.copyWith(
              bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
            ),
            showFilters: true,
            showSummaryGrid: true,
            cardCount: 3,
          );
        }

        final List<AssignedOrderModel> orders = controller.visibleOrders;

        return CustomScrollView(
          key: const ValueKey<String>('orders_list_view'),
          slivers: <Widget>[
            SliverPadding(
              padding: AppPadding.screen.copyWith(
                bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const OrderStatusFilterTabs(),
                  SizedBox(height: 30.sp),
                  const OrdersSummaryGrid(),
                  SizedBox(height: 24.sp),
                  if (orders.isEmpty)
                    const EmptyStateWidget(
                      icon: Iconsax.shopping_cart,
                      title: 'no_orders_found',
                      subtitle: 'no_orders_found_subtitle',
                    )
                  else
                    for (AssignedOrderModel order in orders) ...<Widget>[
                      AssignedOrderCard(order: order),
                      SizedBox(height: 14.sp),
                    ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}
