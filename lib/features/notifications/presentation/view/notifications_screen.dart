import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/list/notification_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/list/notification_summary_card.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/list/notification_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationsScreen extends StatefulWidget {
  final NotificationType? initialType;

  const NotificationsScreen({this.initialType, super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationsController.find.loadNotifications(type: widget.initialType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppRouteScaffold(
      titleKey: 'notifications',
      child: GetBuilder<NotificationsController>(
        autoRemove: false,
        builder: (NotificationsController controller) {
          if (controller.isNotificationsInitialLoading) {
            return SingleChildScrollView(
              padding: AppPadding.screen,
              child: const InitialLoadingSkeleton(
                key: ValueKey<String>('notifications_initial_shimmer'),
                cardCount: 4,
              ),
            );
          }

          if (controller.hasLoadedNotifications && controller.notifications.isEmpty) {
            return EmptyStateWidget(
              icon: Iconsax.notification,
              title: 'no_notifications',
              subtitle: 'no_notifications_subtitle',
              actionText: 'retry',
              onAction: () async => await controller.loadNotifications(type: widget.initialType),
            );
          }

          final List<NotificationModel> notifications = controller.notifications;
          return ListView(
            key: const ValueKey<String>('notifications_screen'),
            padding: AppPadding.screen.copyWith(bottom: 24.sp),
            children: <Widget>[
              const NotificationSummaryCard(),
              SizedBox(height: 16.sp),
              const NotificationFilterTabs(),
              SizedBox(height: 18.sp),
              for (final NotificationModel notification in notifications) ...<Widget>[
                NotificationTile(notification: notification),
                SizedBox(height: 12.sp),
              ],
            ],
          );
        },
      ),
    );
  }
}
