import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_notification_button.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/hub/settings_profile_header.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsTabHeader extends StatelessWidget {
  const SettingsTabHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('profile'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
            ),
            const DashboardNotificationButton(buttonKey: ValueKey<String>('settings_notification_button')),
          ],
        ),
        SizedBox(height: 20.sp),
        const Center(child: SettingsProfileHeader()),
      ],
    );
  }
}
