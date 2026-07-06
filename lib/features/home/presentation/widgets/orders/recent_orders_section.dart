import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/orders/recent_order_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RecentOrdersSection extends StatelessWidget {
  final VoidCallback onSeeAll;

  const RecentOrdersSection({required this.onSeeAll, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('recent_orders'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                'see_all'.tr,
                style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.sp),
        GetBuilder<HomeController>(
          builder: (HomeController controller) {
            final List<HomeRecentOrderModel> orders = controller.dashboard.recentOrders;
            if (orders.isEmpty) {
              return const EmptyStateWidget(
                icon: Iconsax.receipt_text,
                title: 'no_recent_orders',
                subtitle: 'dashboard_live_statistics',
              );
            }

            return Column(
              children: <Widget>[
                for (int index = 0; index < orders.length; index += 1) ...<Widget>[
                  RecentOrderTile(order: orders[index]),
                  if (index != orders.length - 1) SizedBox(height: 12.sp),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
