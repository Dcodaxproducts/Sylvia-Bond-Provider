import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/controller/dashboard_controller.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/order_history_performance_screen.dart';
import 'package:sylvia_bond_provider/features/home/presentation/view/home_screen.dart';
import 'package:sylvia_bond_provider/features/items/presentation/view/items_screen.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/view/offers_screen.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/view/orders_screen.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/settings_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      builder: (DashboardController controller) {
        return Scaffold(
          extendBody: true,
          body: switch (controller.selectedNavItem.destination) {
            DashboardNavDestination.home => HomeScreen(
              onAddItem: () => controller.selectNavItem(1),
              onCreateOffer: () => controller.selectNavItem(3),
              onSeeAllOrders: () => AppNav.push(const OrderHistoryPerformanceScreen()),
            ),
            DashboardNavDestination.items => const ItemsScreen(key: ValueKey<String>('items_screen')),
            DashboardNavDestination.orders => const OrdersScreen(),
            DashboardNavDestination.offers => const OffersScreen(),
            DashboardNavDestination.settings => const SettingsScreen(),
          },
          bottomNavigationBar: DashboardBottomNav(
            items: controller.navItems,
            selectedIndex: controller.selectedNavIndex,
            onTap: controller.selectNavItem,
          ),
        );
      },
    );
  }
}
