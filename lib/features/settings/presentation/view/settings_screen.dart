import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/view/business_info_screen.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/chat_threads_screen.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/view/documents_screen.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/order_history_performance_screen.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/performance_analytics_screen.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/view/notification_preferences_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/earnings_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_methods_screen.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/view/edit_profile_screen.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/view/customer_reviews_screen.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/view/refund_requests_screen.dart';
import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/controller/settings_controller.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/change_password_screen.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/privacy_policy_screen.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/hub/settings_tab_header.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/hub/settings_section_card.dart';
import 'package:sylvia_bond_provider/features/support/presentation/view/contact_support_screen.dart';
import 'package:sylvia_bond_provider/features/support/presentation/view/help_center_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('settings_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppTabAppBar(height: 240, child: SettingsTabHeader()),
      body: GetBuilder<SettingsController>(
        builder: (SettingsController controller) {
          if (controller.isInitialLoading) {
            return ScreenInitialShimmer(
              key: const ValueKey<String>('settings_initial_shimmer'),
              padding: AppPadding.screen.copyWith(
                bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
              ),
              cardCount: 4,
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(
                  bottom: DashboardBottomNavMetrics.contentBottomPadding(context),
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    for (SectionModel section in controller.sections) ...<Widget>[
                      SettingsSectionCard(section: section, onItemTap: (ItemModel item) => _openItem(item)),
                      SizedBox(height: 16.sp),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 48.sp,
                      child: GetBuilder<AuthController>(
                        autoRemove: false,
                        builder: (AuthController authController) => PrimaryButton(
                          text: 'logout',
                          color: const Color(0xFFD2141C),
                          isLoading: authController.isLoading,
                          onPressed: () async => await _logout(authController),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openItem(ItemModel item) {
    switch (item.id) {
      case 'profile':
        AppNav.push(const EditProfileScreen());
        break;
      case 'email':
        AppNav.push(const NotificationPreferencesScreen());
        break;
      case 'business_information':
        AppNav.push(const BusinessInfoScreen());
        break;
      case 'documents':
        AppNav.push(const DocumentsScreen());
        break;
      case 'order_history':
        AppNav.push(const OrderHistoryPerformanceScreen());
        break;
      case 'performance_analytics':
        AppNav.push(const PerformanceAnalyticsScreen());
        break;
      case 'refund_requests':
        AppNav.push(const RefundRequestsScreen());
        break;
      case 'earnings':
        AppNav.push(const EarningsScreen());
        break;
      case 'payout_methods':
        AppNav.push(const PayoutMethodsScreen());
        break;
      case 'password':
        AppNav.push(const ChangePasswordScreen());
        break;
      case 'help_center':
        AppNav.push(const HelpCenterScreen());
        break;
      case 'contact_us':
        AppNav.push(const ContactSupportScreen());
        break;
      case 'privacy_policy':
        AppNav.push(const PrivacyPolicyScreen());
        break;
      case 'ratings':
        AppNav.push(const CustomerReviewsScreen());
        break;
      case 'chat':
        AppNav.push(const ChatThreadsScreen());
        break;
      default:
        break;
    }
  }

  Future<void> _logout(AuthController controller) async {
    final bool loggedOut = await controller.logout();
    if (!loggedOut) return;
    await AppNav.pushAndRemoveUntil(const LoginScreen());
  }
}
