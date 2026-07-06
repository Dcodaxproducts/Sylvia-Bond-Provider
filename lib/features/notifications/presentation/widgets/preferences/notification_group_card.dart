import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/widgets/preferences/notification_toggle_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationGroupCard extends StatelessWidget {
  final String titleKey;
  final List<NotificationSettingModel> settings;

  const NotificationGroupCard({required this.titleKey, required this.settings, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: AppPadding.only(left: 2, bottom: 8),
          child: Text(
            titleKey.tr,
            style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            children: <Widget>[
              for (int index = 0; index < settings.length; index += 1) ...<Widget>[
                NotificationToggleTile(setting: settings[index]),
                if (index != settings.length - 1)
                  Divider(height: 1.sp, indent: 14.sp, endIndent: 14.sp, color: context.theme.dividerColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
