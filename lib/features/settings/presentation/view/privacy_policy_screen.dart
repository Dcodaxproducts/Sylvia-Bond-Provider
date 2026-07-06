import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/controller/settings_controller.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/privacy/privacy_info_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppRouteScaffold(
      titleKey: 'privacy_policy',
      bottomNavigationBar: Padding(
        padding: AppPadding.p16.copyWith(top: 0, bottom: 24.sp),
        child: SizedBox(
          width: double.infinity,
          height: 48.sp,
          child: const PrimaryButton(text: 'accept_continue', onPressed: AppNav.back),
        ),
      ),
      child: GetBuilder<SettingsController>(
        builder: (SettingsController controller) {
          return ListView(
            padding: AppPadding.screen.copyWith(bottom: 16.sp),
            children: <Widget>[
              Text('privacy_introduction'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 8.sp),
              Text(
                'privacy_intro_body'.tr,
                style: context.font12.copyWith(
                  color: context.theme.hintColor,
                  fontWeight: FontWeight.w400,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 18.sp),
              Text('data_we_collect'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 10.sp),
              for (PrivacyInfoModel info in controller.privacySections) ...<Widget>[
                PrivacyInfoCard(info: info),
                SizedBox(height: 10.sp),
              ],
            ],
          );
        },
      ),
    );
  }
}
