import 'package:sylvia_bond_provider/imports.dart';

class OrderNotificationsHeader extends StatelessWidget {
  const OrderNotificationsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(
          child: AppRouteHeader(
            titleKey: 'notifications',
            onBack: AppNav.back,
            backButtonKey: ValueKey<String>('order_notifications_back_button'),
          ),
        ),
      ],
    );
  }
}
