import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_tab_header.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrdersHeader extends StatelessWidget {
  const OrdersHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardTabHeader(
      titleKey: 'orders',
      notificationButtonKey: ValueKey<String>('orders_notification_button'),
    );
  }
}
