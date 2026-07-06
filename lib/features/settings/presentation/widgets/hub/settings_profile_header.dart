import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/hub/settings_profile_header_content.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsProfileHeader extends StatelessWidget {
  const SettingsProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      autoRemove: false,
      builder: (ProfileController controller) {
        if (!Get.isRegistered<HomeController>() || Get.isPrepared<HomeController>()) {
          return SettingsProfileHeaderContent(
            displayName: controller.profile.nameKey,
            handle: controller.profile.handle,
            memberSinceKey: controller.profile.memberSinceKey,
            avatarUrl: controller.profile.avatarUrl,
          );
        }

        return GetBuilder<HomeController>(
          autoRemove: false,
          builder: (HomeController homeController) {
            final String displayName = homeController.hasLoaded
                ? homeController.dashboard.provider.businessName
                : controller.profile.nameKey;
            final String avatarUrl =
                homeController.dashboard.provider.avatarUrl ?? controller.profile.avatarUrl;
            return SettingsProfileHeaderContent(
              displayName: displayName,
              handle: controller.profile.handle,
              memberSinceKey: controller.profile.memberSinceKey,
              avatarUrl: avatarUrl,
            );
          },
        );
      },
    );
  }
}
