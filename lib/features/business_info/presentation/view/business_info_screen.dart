import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/core/widgets/confirmation_sheet.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/controller/business_info_controller.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_info_form.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessInfoScreen extends StatefulWidget {
  const BusinessInfoScreen({super.key});

  @override
  State<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  final GlobalKey<BusinessInfoFormState> _businessInfoFormKey = GlobalKey<BusinessInfoFormState>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BusinessInfoController>(
      autoRemove: false,
      builder: (BusinessInfoController controller) {
        return AppRouteScaffold(
          titleKey: 'business_info',
          bottomNavigationBar: controller.isInitialLoading
              ? null
              : Padding(
                  padding: AppPadding.p16.copyWith(top: 0, bottom: 24.sp),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50.sp,
                    child: PrimaryButton(
                      text: 'save_changes',
                      isLoading: controller.isSaving,
                      onPressed: () async => await _confirmAndSubmit(controller),
                      key: const ValueKey<String>('business_info_save_button'),
                    ),
                  ),
                ),
          child: controller.isInitialLoading
              ? SingleChildScrollView(
                  padding: AppPadding.screen,
                  child: const InitialLoadingSkeleton(
                    key: ValueKey<String>('business_info_initial_shimmer'),
                    cardCount: 4,
                  ),
                )
              : ListView(
                  padding: AppPadding.screen.copyWith(bottom: 16.sp),
                  children: <Widget>[
                    BusinessInfoForm(key: _businessInfoFormKey, businessInfo: controller.businessInfo),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _confirmAndSubmit(BusinessInfoController controller) async {
    final BusinessInfoRequestModel? request = _businessInfoFormKey.currentState?.buildValidatedRequest();
    if (request == null) return;

    final bool? confirmed = await ConfirmationSheet.show<bool>(
      title: 'business_info_update_warning_title',
      subtitle: 'business_info_update_warning_subtitle',
      actionText: 'business_info_update_warning_action',
      onAccept: () => AppNav.back<bool>(result: true),
    );
    if (confirmed != true) return;

    final bool updated = await controller.updateBusinessInfo(request: request);
    if (!updated) {
      AppToast.error('business_info_save_failed');
      return;
    }

    AppToast.success('business_info_updated_login_again');
    if (Get.isRegistered<AuthController>()) {
      await AuthController.find.clearSession();
    }
    await AppNav.pushAndRemoveUntil(const LoginScreen());
  }
}
