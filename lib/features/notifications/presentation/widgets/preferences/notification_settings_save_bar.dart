import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationSettingsSaveBar extends StatelessWidget {
  const NotificationSettingsSaveBar({super.key});

  Future<void> _save(NotificationsController controller) async {
    final bool saved = await controller.saveNotificationPreferences();
    if (saved) AppNav.back();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.p16.copyWith(top: 0, bottom: 24.sp),
      child: SizedBox(
        width: double.infinity,
        height: 50.sp,
        child: GetBuilder<NotificationsController>(
          autoRemove: false,
          builder: (NotificationsController controller) {
            return PrimaryButton(
              text: 'save_changes',
              isLoading: controller.isSavingNotificationPreferences,
              onPressed: () => _save(controller),
            );
          },
        ),
      ),
    );
  }
}
