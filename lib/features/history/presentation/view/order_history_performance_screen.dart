import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/performance_analytics_screen.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/charts/history_revenue_card.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/filters/history_order_filters.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/orders/history_recent_orders_section.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/summary/history_completion_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderHistoryPerformanceScreen extends StatelessWidget {
  const OrderHistoryPerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('order_history_performance_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'order_history_performance', onBack: AppNav.back),
      body: GetBuilder<HistoryController>(
        autoRemove: false,
        builder: (HistoryController controller) {
          if (controller.isInitialLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('history_initial_shimmer'),
              showSummaryGrid: true,
              cardCount: 3,
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    const HistoryOrderFilters(),
                    SizedBox(height: 18.sp),
                    HistoryCompletionCard(
                      data: controller.data,
                      onOpenAnalytics: () => AppNav.push(const PerformanceAnalyticsScreen()),
                    ),
                    SizedBox(height: 24.sp),
                    HistoryRevenueCard(data: controller.data),
                    SizedBox(height: 18.sp),
                    HistoryRecentOrdersSection(titleKey: 'order_history', orders: controller.visibleOrders),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
