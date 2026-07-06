import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/customer_chat_screen.dart';
import 'package:sylvia_bond_provider/features/support/data/enum/support_action_type.dart';
import 'package:sylvia_bond_provider/features/support/data/model/models.dart';
import 'package:sylvia_bond_provider/features/support/presentation/controller/support_controller.dart';
import 'package:sylvia_bond_provider/features/support/presentation/widgets/contact/support_contact_form.dart';
import 'package:sylvia_bond_provider/features/support/presentation/widgets/contact/support_option_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('contact_support_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'contact_support', onBack: AppNav.back),
      body: GetBuilder<SupportController>(
        builder: (SupportController controller) {
          return ListView(
            padding: AppPadding.screen.copyWith(bottom: 24.sp),
            children: <Widget>[
              Text('how_can_we_help'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 4.sp),
              Text(
                'contact_us_intro'.tr,
                style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
              ),
              SizedBox(height: 16.sp),
              for (SupportOptionModel option in controller.contactOptions) ...<Widget>[
                if (option.actionType == SupportActionType.chat &&
                    Get.isRegistered<ChatController>() &&
                    Get.isRegistered<ApiClient>())
                  GetBuilder<ChatController>(
                    autoRemove: false,
                    builder: (ChatController chatController) {
                      return SupportOptionCard(
                        option: option,
                        isLoading: chatController.isStartingSupportChat,
                        onTap: () => _openOption(option),
                      );
                    },
                  )
                else
                  SupportOptionCard(option: option, onTap: () => _openOption(option)),
                SizedBox(height: 10.sp),
              ],
              SizedBox(height: 8.sp),
              const SupportContactForm(),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openOption(SupportOptionModel option) async {
    switch (option.actionType) {
      case SupportActionType.call:
        await SupportController.find.callSupport();
        break;
      case SupportActionType.email:
        await SupportController.find.openEmailDraft(
          subject: 'Provider support',
          message: 'Please describe your issue here.',
        );
        break;
      case SupportActionType.chat:
        if (!Get.isRegistered<ChatController>() || !Get.isRegistered<ApiClient>()) {
          AppDialog.showToast('support_action_failed'.tr, type: AppToastType.error);
          break;
        }
        final String? threadId = await ChatController.find.startSupportChat();
        if (threadId != null) {
          AppNav.push(CustomerChatScreen(threadId: threadId));
        }
        break;
    }
  }
}
