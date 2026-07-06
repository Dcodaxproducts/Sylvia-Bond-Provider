import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_notification_button.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardTabHeader extends StatelessWidget {
  final String titleKey;
  final Key notificationButtonKey;

  const DashboardTabHeader({required this.titleKey, required this.notificationButtonKey, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            titleKey.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font24.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 12.sp),
        DashboardNotificationButton(buttonKey: notificationButtonKey),
      ],
    );
  }
}
