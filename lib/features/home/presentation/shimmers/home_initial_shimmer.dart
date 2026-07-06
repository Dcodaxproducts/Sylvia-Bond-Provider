import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeInitialShimmer extends StatelessWidget {
  const HomeInitialShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const ValueKey<String>('home_initial_shimmer'),
      slivers: <Widget>[
        SliverPadding(
          padding: AppPadding.screen.copyWith(
            bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              SizedBox(height: 2.sp),
              Row(
                children: <Widget>[
                  const SkeletonCircle(size: 40),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SkeletonLine(width: 104.sp, height: 12),
                        SizedBox(height: 8.sp),
                        SkeletonLine(width: 188.sp, height: 16),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  const SkeletonBox(width: 40, height: 40),
                ],
              ),
              SizedBox(height: 32.sp),
              SkeletonLine(width: 214.sp, height: 24),
              SizedBox(height: 10.sp),
              SkeletonLine(width: 180.sp, height: 14),
              SizedBox(height: 22.sp),
              Row(
                children: <Widget>[
                  const Expanded(child: SkeletonBox(height: 56)),
                  SizedBox(width: 12.sp),
                  const Expanded(child: SkeletonBox(height: 56)),
                ],
              ),
              SizedBox(height: 18.sp),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12.sp,
                crossAxisSpacing: 12.sp,
                childAspectRatio: 1.58,
                children: const <Widget>[
                  SkeletonBox(height: 120),
                  SkeletonBox(height: 120),
                  SkeletonBox(height: 120),
                  SkeletonBox(height: 120),
                ],
              ),
              SizedBox(height: 24.sp),
              const SkeletonBox(height: 250),
              SizedBox(height: 24.sp),
              SkeletonLine(width: 170.sp, height: 24),
              SizedBox(height: 14.sp),
              const SkeletonListTile(),
              const SkeletonListTile(),
            ]),
          ),
        ),
      ],
    );
  }
}
