import 'package:sylvia_bond_provider/core/widgets/primary_switch.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationToggleTile extends StatefulWidget {
  final NotificationSettingModel setting;

  const NotificationToggleTile({required this.setting, super.key});

  @override
  State<NotificationToggleTile> createState() => _NotificationToggleTileState();
}

class _NotificationToggleTileState extends State<NotificationToggleTile> {
  late final ValueNotifier<bool> _enabled;

  @override
  void initState() {
    super.initState();
    _enabled = ValueNotifier<bool>(widget.setting.enabled);
  }

  @override
  void didUpdateWidget(covariant NotificationToggleTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.setting.enabled != widget.setting.enabled) {
      _enabled.value = widget.setting.enabled;
    }
  }

  @override
  void dispose() {
    _enabled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.only(left: 14, top: 10, right: 12, bottom: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(widget.setting.titleKey.tr, style: context.font12.copyWith(fontWeight: FontWeight.w500)),
                SizedBox(height: 3.sp),
                Text(
                  widget.setting.subtitleKey.tr,
                  style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          PrimarySwitch(
            enabled: _enabled,
            onChanged: (_) => NotificationsController.find.toggleNotification(widget.setting.id),
          ),
        ],
      ),
    );
  }
}
