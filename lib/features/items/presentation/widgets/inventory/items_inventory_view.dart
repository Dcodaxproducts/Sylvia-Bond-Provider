import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/inventory_item_card.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_search_bar.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsInventoryView extends StatelessWidget {
  const ItemsInventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemsController>(
      autoRemove: false,
      builder: (ItemsController controller) {
        if (controller.isInitialLoading) {
          return ScreenInitialShimmer(
            key: const ValueKey<String>('items_initial_shimmer'),
            padding: AppPadding.screen.copyWith(
              bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
            ),
            showSearch: true,
            showFilters: true,
            cardCount: 4,
          );
        }

        final List<InventoryItemModel> items = controller.filteredItems;

        return CustomScrollView(
          key: const ValueKey<String>('items_inventory_view'),
          slivers: <Widget>[
            SliverPadding(
              padding: AppPadding.screen.copyWith(
                bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const ItemsSearchBar(),
                  SizedBox(height: 24.sp),
                  const ItemsFilterTabs(),
                  SizedBox(height: 18.sp),
                  if (items.isEmpty)
                    const EmptyStateWidget(
                      icon: Iconsax.box,
                      title: 'no_items_found',
                      subtitle: 'no_items_found_subtitle',
                    )
                  else
                    for (InventoryItemModel item in items) ...<Widget>[
                      InventoryItemCard(item: item),
                      SizedBox(height: 12.sp),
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
