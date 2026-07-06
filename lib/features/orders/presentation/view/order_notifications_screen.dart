import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/notifications/order_notifications_header.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/notifications/order_notifications_section.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderNotificationsScreen extends StatelessWidget {
  const OrderNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('order_notifications_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: GetBuilder<OrdersController>(
          builder: (OrdersController controller) {
            final List<OrderNotificationSectionModel> sections = controller.notificationSections;

            return CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: AppPadding.screen.copyWith(top: 20.sp, bottom: 28.sp),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(<Widget>[
                      const OrderNotificationsHeader(),
                      SizedBox(height: 30.sp),
                      for (OrderNotificationSectionModel section in sections) ...<Widget>[
                        OrderNotificationsSection(section: section),
                        SizedBox(height: 28.sp),
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
