import 'package:sylvia_bond_provider/features/orders/presentation/widgets/assigned_orders_list_view.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/orders_header.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('orders_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppTabAppBar(child: OrdersHeader()),
      body: const AssignedOrdersListView(),
    );
  }
}
