import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/view/refund_request_detail_screen.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/filters/refund_search_bar.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/filters/refund_status_tabs.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/list/refund_request_card.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/summary/refund_summary_grid.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundRequestsScreen extends StatelessWidget {
  const RefundRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('refund_requests_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'refund_requests', onBack: AppNav.back),
      body: GetBuilder<RefundsController>(
        builder: (RefundsController controller) {
          if (controller.isInitialLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('refund_requests_initial_shimmer'),
              showSearch: true,
              showFilters: true,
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
                    const RefundSearchBar(),
                    SizedBox(height: 14.sp),
                    const RefundStatusTabs(),
                    if (controller.isRefreshing) ...<Widget>[
                      SizedBox(height: 10.sp),
                      LinearProgressIndicator(
                        minHeight: 2.sp,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                        color: AppColors.primary,
                      ),
                    ],
                    SizedBox(height: 18.sp),
                    RefundSummaryGrid(summary: controller.data.summary),
                    SizedBox(height: 22.sp),
                    Text('refund_requests'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 12.sp),
                    if (controller.requests.isEmpty)
                      EmptyStateWidget(
                        icon: Iconsax.receipt_text,
                        title: 'no_refund_requests',
                        subtitle: 'no_refund_requests_subtitle',
                        actionText: 'retry',
                        onAction: controller.loadRefunds,
                      )
                    else
                      for (RefundRequestModel refund in controller.requests) ...<Widget>[
                        RefundRequestCard(
                          refund: refund,
                          onTap: () => AppNav.push(RefundRequestDetailScreen(refundId: refund.id)),
                        ),
                        SizedBox(height: 12.sp),
                      ],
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
