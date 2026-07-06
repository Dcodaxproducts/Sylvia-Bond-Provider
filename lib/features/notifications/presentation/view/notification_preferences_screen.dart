import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/preferences/notification_group_card.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/preferences/notification_settings_save_bar.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationsController.find.loadNotificationPreferences();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppRouteScaffold(
      titleKey: 'user_setting',
      bottomNavigationBar: const NotificationSettingsSaveBar(),
      child: GetBuilder<NotificationsController>(
        autoRemove: false,
        builder: (NotificationsController controller) {
          if (controller.isInitialLoading) {
            return SingleChildScrollView(
              padding: AppPadding.screen,
              child: const InitialLoadingSkeleton(
                key: ValueKey<String>('user_settings_initial_shimmer'),
                cardCount: 3,
              ),
            );
          }

          final List<NotificationSettingModel> settings = controller.notificationSettings;
          return ListView(
            padding: AppPadding.screen.copyWith(bottom: 16.sp),
            children: <Widget>[
              NotificationGroupCard(
                titleKey: 'order_alerts',
                settings: settings.take(3).toList(growable: false),
              ),
              SizedBox(height: 18.sp),
              NotificationGroupCard(
                titleKey: 'account_activity',
                settings: settings.skip(3).take(2).toList(growable: false),
              ),
              SizedBox(height: 18.sp),
              NotificationGroupCard(
                titleKey: 'marketing_updates',
                settings: settings.skip(5).toList(growable: false),
              ),
              SizedBox(height: 14.sp),
              Text(
                'marketing_unsubscribe_note'.tr,
                textAlign: TextAlign.center,
                style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
              ),
            ],
          );
        },
      ),
    );
  }
}
