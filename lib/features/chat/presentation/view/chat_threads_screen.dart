import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/customer_chat_screen.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_thread_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatThreadsScreen extends StatelessWidget {
  const ChatThreadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('chat_threads_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'customer_chat', onBack: AppNav.back),
      body: GetBuilder<ChatController>(
        autoRemove: false,
        builder: (ChatController controller) {
          if (controller.isInitialLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('chat_threads_initial_shimmer'),
              cardCount: 5,
            );
          }

          final List<ChatThreadModel> threads = controller.threads;
          if (threads.isEmpty) {
            return const EmptyStateWidget(
              key: ValueKey<String>('chat_threads_empty_state'),
              icon: Iconsax.message,
              title: 'no_chat_threads',
              subtitle: 'no_chat_threads_subtitle',
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 28.sp),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((BuildContext context, int index) {
                    final ChatThreadModel thread = threads[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.sp),
                      child: ChatThreadTile(
                        thread: thread,
                        onTap: () => AppNav.push(CustomerChatScreen(threadId: thread.id)),
                      ),
                    );
                  }, childCount: threads.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
