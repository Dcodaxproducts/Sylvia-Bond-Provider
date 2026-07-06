import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/header/dashboard_notification_button.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (HomeController controller) {
        final String businessName = controller.dashboard.provider.businessName;
        return Row(
          children: <Widget>[
            Container(
              key: const ValueKey<String>('dashboard_avatar'),
              width: 40.sp,
              height: 40.sp,
              decoration: BoxDecoration(
                color: const Color(0xFFC6844E),
                shape: BoxShape.circle,
                border: Border.all(color: context.theme.dividerColor),
              ),
              child: Icon(Iconsax.user, color: Colors.white, size: 22.sp),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'dashboard_greeting'.tr,
                    style: context.font12.copyWith(
                      color: context.theme.hintColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 2.sp),
                  Text(
                    businessName.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font16.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.sp),
            const DashboardNotificationButton(buttonKey: ValueKey<String>('home_notification_button')),
          ],
        );
      },
    );
  }
}
