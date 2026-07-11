import 'package:sylvia_bond_provider/imports.dart';

class UploadPickerAddButton extends StatelessWidget {
  final String pickerId;
  final String labelKey;
  final bool enabled;
  final ValueNotifier<bool> isPicking;
  final VoidCallback onTap;

  const UploadPickerAddButton({
    required this.pickerId,
    required this.labelKey,
    required this.enabled,
    required this.isPicking,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isPicking,
      builder: (BuildContext context, bool picking, Widget? child) {
        return InkWell(
          key: ValueKey<String>('upload_picker_add_$pickerId'),
          borderRadius: AppRadius.r12,
          onTap: enabled && !picking ? onTap : null,
          child: Container(
            width: 96.sp,
            height: 96.sp,
            decoration: BoxDecoration(
              color: context.theme.scaffoldBackgroundColor,
              borderRadius: AppRadius.r12,
              border: Border.all(color: context.theme.dividerColor),
            ),
            child: picking
                ? const Loading(size: 20)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Iconsax.add,
                        size: 22.sp,
                        color: enabled ? AppColors.primary : context.theme.hintColor,
                      ),
                      SizedBox(height: 6.sp),
                      Text(
                        labelKey.tr,
                        style: context.font12.copyWith(
                          color: enabled ? AppColors.primary : context.theme.hintColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
