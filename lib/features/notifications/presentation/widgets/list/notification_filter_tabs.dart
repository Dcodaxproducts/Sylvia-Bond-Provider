import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_filter.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationFilterTabs extends StatelessWidget {
  const NotificationFilterTabs({super.key});

  static const List<NotificationFilter> _visibleFilters = <NotificationFilter>[
    NotificationFilter.all,
    NotificationFilter.unread,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      autoRemove: false,
      builder: (NotificationsController controller) {
        return AppFilterTabs<NotificationFilter>(
          keyPrefix: 'notification_filter',
          items: _visibleFilters
              .map(
                (NotificationFilter filter) => AppFilterTabItem<NotificationFilter>(
                  value: filter,
                  labelKey: filter.labelKey,
                  keyId: filter.labelKey,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedFilter,
          onChanged: controller.selectFilter,
        );
      },
    );
  }
}
