import 'package:sylvia_bond_provider/imports.dart';

class AppRouteHeader extends StatelessWidget {
  final String titleKey;
  final VoidCallback onBack;
  final Key? backButtonKey;

  const AppRouteHeader({required this.titleKey, required this.onBack, this.backButtonKey, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Material(
          color: context.theme.cardColor,
          borderRadius: AppRadius.r12,
          child: InkWell(
            key: backButtonKey,
            borderRadius: AppRadius.r12,
            onTap: onBack,
            child: Container(
              width: 40.sp,
              height: 40.sp,
              decoration: BoxDecoration(
                borderRadius: AppRadius.r12,
                border: Border.all(color: context.theme.dividerColor),
              ),
              child: Icon(Iconsax.arrow_left_2, size: 20.sp, color: context.theme.iconTheme.color),
            ),
          ),
        ),
        SizedBox(width: 16.sp),
        Expanded(
          child: Text(
            titleKey.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font20.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class AppRouteAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleKey;
  final VoidCallback onBack;
  final Key? backButtonKey;
  final List<Widget>? actions;

  const AppRouteAppBar({
    required this.titleKey,
    required this.onBack,
    this.backButtonKey,
    this.actions,
    super.key,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 72.sp,
      titleSpacing: 0,
      title: Padding(
        padding: AppPadding.screen.copyWith(top: 0, bottom: 0),
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppRouteHeader(titleKey: titleKey, onBack: onBack, backButtonKey: backButtonKey),
            ),
            if (actions != null) ...<Widget>[SizedBox(width: 12.sp), ...actions!],
          ],
        ),
      ),
    );
  }
}

class AppTabAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget child;
  final double height;

  const AppTabAppBar({required this.child, this.height = 72, super.key});

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: height.sp,
      titleSpacing: 0,
      title: Padding(padding: AppPadding.screen.copyWith(top: 0, bottom: 0), child: child),
    );
  }
}
