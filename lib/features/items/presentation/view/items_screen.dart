import 'package:sylvia_bond_provider/core/widgets/primary_fab.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_tab_header.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/items/presentation/view/add_item_screen.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_inventory_view.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTabAppBar(
        child: DashboardTabHeader(
          titleKey: 'inventory',
          notificationButtonKey: ValueKey<String>('items_notification_button'),
        ),
      ),
      body: const ItemsInventoryView(),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: DashboardBottomNavMetrics.fabBottomPadding(context)),
        child: PrimaryFAB(
          buttonKey: const ValueKey<String>('items_add_button'),
          onPressed: () => AppNav.push(const AddItemScreen()),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
