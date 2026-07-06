import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatComposer extends StatefulWidget {
  final ChatThreadModel thread;

  const ChatComposer({required this.thread, super.key});

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final bool sent = await ChatController.find.sendMessage(widget.thread.id, _messageController.text);
    if (sent) {
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSending = ChatController.find.isSendingMessage(widget.thread.id);
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: SizedBox(
                height: 42.sp,
                child: CustomTextField(
                  controller: _messageController,
                  hintText: 'type_your_message'.tr,
                  suffixIcon: Iconsax.emoji_happy,
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
            SizedBox(width: 8.sp),
            SizedBox(
              width: 40.sp,
              height: 40.sp,
              child: IconButton.filled(
                key: const ValueKey<String>('chat_send_button'),
                style: ButtonStyle(
                  backgroundColor: const WidgetStatePropertyAll(AppColors.primary),
                  shape: WidgetStatePropertyAll(AppRadius.r12Shape),
                ),
                onPressed: isSending ? null : _send,
                icon: isSending
                    ? SizedBox(
                        key: const ValueKey<String>('chat_send_loading'),
                        width: 16.sp,
                        height: 16.sp,
                        child: CircularProgressIndicator(strokeWidth: 2.sp, color: Colors.white),
                      )
                    : Icon(Iconsax.send_1, color: Colors.white, size: 18.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.sp),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.thread.quickReplyKeys
                .map((String key) {
                  return Padding(
                    padding: EdgeInsetsDirectional.only(end: 8.sp),
                    child: ActionChip(
                      key: ValueKey<String>('quick_reply_$key'),
                      label: Text(key.tr),
                      onPressed: () => _messageController.text = key.tr,
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}
