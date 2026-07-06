import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/widgets/chat_thread_avatar.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatThreadHeader extends StatelessWidget {
  final ChatThreadModel thread;

  const ChatThreadHeader({required this.thread, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.screen.copyWith(bottom: 12.sp),
      child: Row(
        children: <Widget>[
          Material(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r12,
            child: InkWell(
              borderRadius: AppRadius.r12,
              onTap: AppNav.back,
              child: Container(
                width: 40.sp,
                height: 40.sp,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.r12,
                  border: Border.all(color: context.theme.dividerColor),
                ),
                child: Icon(Iconsax.arrow_left_2, size: 20.sp, color: context.theme.iconTheme.color),
              ),
            ),
          ),
          SizedBox(width: 14.sp),
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              ChatThreadAvatar(initials: thread.customerInitials, size: 40),
              if (thread.activeNow)
                PositionedDirectional(
                  end: -1.sp,
                  bottom: 1.sp,
                  child: Container(
                    width: 10.sp,
                    height: 10.sp,
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      shape: BoxShape.circle,
                      border: Border.all(color: context.theme.scaffoldBackgroundColor, width: 2.sp),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  thread.customerNameKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font14.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 2.sp),
                Text(
                  thread.orderMetaKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
