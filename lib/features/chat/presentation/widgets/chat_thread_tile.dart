import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_thread_avatar.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatThreadTile extends StatelessWidget {
  final ChatThreadModel thread;
  final VoidCallback onTap;

  const ChatThreadTile({required this.thread, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.theme.cardColor,
      shape: RoundedSuperellipseBorder(
        borderRadius: AppRadius.r16,
        side: BorderSide(color: context.theme.dividerColor),
      ),
      child: InkWell(
        key: ValueKey<String>('chat_thread_${thread.id}'),
        customBorder: AppRadius.r16Shape,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 88.sp),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 18.sp),
            child: Row(
              children: <Widget>[
                Stack(
                  key: ValueKey<String>('chat_thread_avatar_${thread.id}'),
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    ChatThreadAvatar(initials: thread.customerInitials, size: 46),
                    if (thread.activeNow)
                      PositionedDirectional(
                        key: ValueKey<String>('chat_thread_online_dot_${thread.id}'),
                        end: 1.sp,
                        bottom: 0,
                        child: Container(
                          width: 12.sp,
                          height: 12.sp,
                          decoration: BoxDecoration(
                            color: const Color(0xFF16A34A),
                            shape: BoxShape.circle,
                            border: Border.all(color: context.theme.cardColor, width: 2.sp),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 18.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        thread.customerNameKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font16.copyWith(fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 5.sp),
                      Text(
                        thread.orderMetaKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font12.copyWith(
                          color: context.theme.hintColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 14.sp),
                Icon(Iconsax.arrow_right_3, size: 20.sp, color: context.theme.hintColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
