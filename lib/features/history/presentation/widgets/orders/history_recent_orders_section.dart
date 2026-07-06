import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/orders/history_order_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryRecentOrdersSection extends StatelessWidget {
  final String titleKey;
  final List<HistoryOrderModel> orders;
  final VoidCallback? onViewAll;

  const HistoryRecentOrdersSection({
    this.titleKey = 'recent_orders',
    required this.orders,
    this.onViewAll,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(titleKey.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
            ),
            if (onViewAll != null)
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  'view_all'.tr,
                  style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.sp),
        if (orders.isEmpty)
          const EmptyStateWidget(
            icon: Iconsax.box,
            title: 'no_orders_found',
            subtitle: 'no_orders_found_subtitle',
          )
        else
          for (int index = 0; index < orders.length; index += 1) ...<Widget>[
            HistoryOrderTile(order: orders[index]),
            if (index != orders.length - 1) SizedBox(height: 14.sp),
          ],
      ],
    );
  }
}
