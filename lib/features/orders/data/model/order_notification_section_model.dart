import 'package:sylvia_bond_provider/features/orders/data/model/order_notification_model.dart';

class OrderNotificationSectionModel {
  final String titleKey;
  final List<OrderNotificationModel> notifications;

  const OrderNotificationSectionModel({required this.titleKey, required this.notifications});
}
