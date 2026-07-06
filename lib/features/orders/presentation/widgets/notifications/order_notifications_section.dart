import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/notifications/order_notification_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderNotificationsSection extends StatelessWidget {
  final OrderNotificationSectionModel section;

  const OrderNotificationsSection({required this.section, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(section.titleKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 14.sp),
        for (OrderNotificationModel notification in section.notifications) ...<Widget>[
          OrderNotificationTile(notification: notification),
          if (notification != section.notifications.last) SizedBox(height: 12.sp),
        ],
      ],
    );
  }
}
