import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/shimmers/home_initial_shimmer.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/header/home_header.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/orders/recent_orders_section.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/performance/home_performance_card.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/shared/home_section_header.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/summary/home_action_row.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/summary/home_metric_grid.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onAddItem;
  final VoidCallback onCreateOffer;
  final VoidCallback onSeeAllOrders;

  const HomeScreen({
    required this.onAddItem,
    required this.onCreateOffer,
    required this.onSeeAllOrders,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (HomeController controller) {
        return Scaffold(
          key: const ValueKey<String>('home_screen'),
          backgroundColor: context.theme.scaffoldBackgroundColor,
          appBar: controller.isInitialLoading ? null : const AppTabAppBar(child: HomeHeader()),
          body: controller.isInitialLoading
              ? const HomeInitialShimmer()
              : CustomScrollView(
                  key: const ValueKey<String>('home_scroll_view'),
                  slivers: <Widget>[
                    SliverPadding(
                      padding: AppPadding.screen.copyWith(
                        bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
                      ),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate(<Widget>[
                          const HomeSectionHeader(
                            titleKey: 'operational_summary',
                            subtitleKey: 'dashboard_live_statistics',
                          ),
                          SizedBox(height: 18.sp),
                          HomeActionRow(onAddItem: onAddItem, onCreateOffer: onCreateOffer),
                          SizedBox(height: 18.sp),
                          const HomeMetricGrid(),
                          SizedBox(height: 12.sp),
                          const HomePerformanceCard(),
                          SizedBox(height: 24.sp),
                          RecentOrdersSection(onSeeAll: onSeeAllOrders),
                        ]),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
