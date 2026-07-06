import 'package:sylvia_bond_provider/features/chat/data/enum/chat_message_type.dart';
import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessageModel message;

  const ChatMessageBubble({required this.message, super.key});

  @override
  Widget build(BuildContext context) {
    final bool fromProvider = message.fromProvider;
    return Align(
      alignment: fromProvider ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Column(
        crossAxisAlignment: fromProvider ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            key: _bubbleKey,
            constraints: BoxConstraints(maxWidth: 260.sp),
            padding: message.type == ChatMessageType.image ? AppPadding.p4 : AppPadding.p16,
            decoration: BoxDecoration(
              color: fromProvider ? AppColors.primary : context.theme.cardColor,
              borderRadius: AppRadius.r16,
              border: Border.all(color: fromProvider ? AppColors.primary : context.theme.dividerColor),
            ),
            child: _BubbleContent(message: message),
          ),
          SizedBox(height: 4.sp),
          Text(
            message.timeKey.tr,
            style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Key? get _bubbleKey {
    return switch (message.type) {
      ChatMessageType.image => const ValueKey<String>('chat_photo_message'),
      ChatMessageType.voice => const ValueKey<String>('chat_voice_message'),
      ChatMessageType.text => null,
    };
  }
}

class _BubbleContent extends StatelessWidget {
  final ChatMessageModel message;

  const _BubbleContent({required this.message});

  @override
  Widget build(BuildContext context) {
    return switch (message.type) {
      ChatMessageType.text => Text(
        message.bodyKey.tr,
        style: context.font12.copyWith(
          color: message.fromProvider ? Colors.white : context.theme.textTheme.bodyMedium?.color,
          fontWeight: FontWeight.w400,
          height: 1.35,
        ),
      ),
      ChatMessageType.image => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _ImageMessageVisual(message: message),
          SizedBox(height: 8.sp),
          Text(
            message.bodyKey.tr,
            style: context.font10.copyWith(
              color: message.fromProvider ? Colors.white : context.theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      ChatMessageType.voice => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 28.sp,
            height: 28.sp,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.20), shape: BoxShape.circle),
            child: Icon(Iconsax.play, color: Colors.white, size: 14.sp),
          ),
          SizedBox(width: 10.sp),
          SizedBox(
            width: 80.sp,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Icon(Iconsax.sound, color: Colors.white, size: 44.sp),
            ),
          ),
          SizedBox(width: 10.sp),
          Flexible(
            child: Text(
              message.bodyKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font10.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    };
  }
}

class _ImageMessageVisual extends StatelessWidget {
  final ChatMessageModel message;

  const _ImageMessageVisual({required this.message});

  @override
  Widget build(BuildContext context) {
    final String? asset = message.asset?.trim();
    if (asset != null && asset.isNotEmpty) {
      return AppImage(
        key: const ValueKey<String>('chat_image_message_asset'),
        asset: asset,
        width: 220.sp,
        height: 220.sp,
        fit: BoxFit.cover,
        borderRadius: AppRadius.r14,
      );
    }
    return Container(
      key: const ValueKey<String>('chat_image_message_placeholder'),
      width: 220.sp,
      height: 160.sp,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: message.fromProvider
            ? Colors.white.withValues(alpha: 0.16)
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.r14,
        border: Border.all(
          color: message.fromProvider ? Colors.white.withValues(alpha: 0.20) : context.theme.dividerColor,
        ),
      ),
      child: Icon(
        Iconsax.gallery,
        size: 32.sp,
        color: message.fromProvider ? Colors.white : AppColors.primary,
      ),
    );
  }
}
