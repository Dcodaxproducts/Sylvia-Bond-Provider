import '../../imports.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title, subtitle, actionText;
  final VoidCallback onAccept;
  final bool isDestructive;
  const ConfirmationDialog._({
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.onAccept,
    this.isDestructive = false,
  });

  /// Shows a confirmation dialog with title, subtitle, and action buttons.
  static Future<T?> show<T>({
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onAccept,
    bool isDestructive = false,
  }) {
    return showDialog<T>(
      context: Get.context!,
      builder: (_) => ConfirmationDialog._(
        title: title,
        subtitle: subtitle,
        actionText: actionText,
        onAccept: onAccept,
        isDestructive: isDestructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: AppPadding.p16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: context.font16.copyWith(fontWeight: FontWeight.w700)),
            Divider(height: 24.sp),
            Text(subtitle, textAlign: TextAlign.center, style: context.font14),
            SizedBox(height: 24.sp),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: PrimaryOutlineButton(text: 'cancel'.tr, onPressed: AppNav.back),
                ),
                SizedBox(width: 16.sp),
                Expanded(
                  child: PrimaryButton(
                    text: actionText,
                    onPressed: onAccept,
                    color: isDestructive ? Colors.red : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
