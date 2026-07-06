import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/analytics/analytics_metric_card.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/analytics/analytics_weekly_revenue_card.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/filters/history_analytics_range_tabs.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PerformanceAnalyticsScreen extends StatelessWidget {
  const PerformanceAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('performance_analytics_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'performance_analytics', onBack: AppNav.back),
      body: GetBuilder<HistoryController>(
        autoRemove: false,
        builder: (HistoryController controller) {
          if (controller.isInitialLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('analytics_initial_shimmer'),
              showFilters: true,
              showSummaryGrid: true,
              cardCount: 3,
            );
          }

          final HistoryData data = controller.data;

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    const HistoryAnalyticsRangeTabs(),
                    if (controller.isRefreshing) ...<Widget>[
                      SizedBox(height: 10.sp),
                      LinearProgressIndicator(
                        minHeight: 2.sp,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                        color: AppColors.primary,
                      ),
                    ],
                    SizedBox(height: 18.sp),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AnalyticsMetricCard(
                            titleKey: 'total_revenue',
                            value: data.analyticsRevenue,
                            delta: data.analyticsRevenueDelta,
                            icon: Iconsax.money,
                          ),
                        ),
                        SizedBox(width: 12.sp),
                        Expanded(
                          child: AnalyticsMetricCard(
                            titleKey: 'completion',
                            value: data.completionRate,
                            delta: data.analyticsCompletionDelta,
                            icon: Iconsax.tick_circle,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.sp),
                    AnalyticsWeeklyRevenueCard(data: data),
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
