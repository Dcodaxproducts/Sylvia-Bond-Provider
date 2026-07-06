import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_composer.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_message_bubble.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_thread_header.dart';
import 'package:sylvia_bond_provider/imports.dart';

class CustomerChatScreen extends StatelessWidget {
  final String threadId;

  const CustomerChatScreen({required this.threadId, super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatController>(
      autoRemove: false,
      builder: (ChatController controller) {
        if (controller.isInitialLoading) {
          return Scaffold(
            key: const ValueKey<String>('chat_initial_shimmer'),
            backgroundColor: context.theme.scaffoldBackgroundColor,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: AppPadding.screen,
                child: const InitialLoadingSkeleton(cardCount: 5),
              ),
            ),
          );
        }

        final ChatThreadModel? thread = controller.chatThreadById(threadId);
        if (thread == null) {
          return Scaffold(
            key: const ValueKey<String>('customer_chat_screen'),
            backgroundColor: context.theme.scaffoldBackgroundColor,
            appBar: const AppRouteAppBar(titleKey: 'customer_chat', onBack: AppNav.back),
            body: SafeArea(
              child: Padding(
                padding: AppPadding.screen,
                child: ErrorStateWidget(message: 'chat_thread_not_found', onRetry: controller.loadThreads),
              ),
            ),
          );
        }
        final List<ChatMessageModel> messages = controller.messagesFor(threadId);

        return Scaffold(
          key: const ValueKey<String>('customer_chat_screen'),
          backgroundColor: context.theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                SizedBox(height: 8.sp),
                ChatThreadHeader(thread: thread),
                Expanded(
                  child: ListView(
                    padding: AppPadding.screen.copyWith(top: 16.sp, bottom: 16.sp),
                    children: <Widget>[
                      for (ChatMessageModel message in messages) ...<Widget>[
                        ChatMessageBubble(message: message),
                        SizedBox(height: 18.sp),
                      ],
                    ],
                  ),
                ),
                Divider(height: 1.sp, color: context.theme.dividerColor),
                Padding(
                  padding: AppPadding.screen.copyWith(top: 10.sp, bottom: 12.sp),
                  child: ChatComposer(thread: thread),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
