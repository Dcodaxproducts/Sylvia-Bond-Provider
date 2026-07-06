import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class InlineReviewReplyComposer extends StatefulWidget {
  final String reviewId;
  final String initialText;

  const InlineReviewReplyComposer({required this.reviewId, required this.initialText, super.key});

  @override
  State<InlineReviewReplyComposer> createState() => _InlineReviewReplyComposerState();
}

class _InlineReviewReplyComposerState extends State<InlineReviewReplyComposer> {
  late final TextEditingController _replyController;

  @override
  void initState() {
    super.initState();
    _replyController = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _sendReply() {
    FocusScope.of(context).unfocus();
    RatingsController.find.saveReply(widget.reviewId, _replyController.text);
  }

  void _cancelReply() {
    FocusScope.of(context).unfocus();
    _replyController.text = widget.initialText;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('inline_reply_composer_${widget.reviewId}'),
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: AppRadius.r12,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 30.sp,
            height: 30.sp,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Text(
              'you'.tr,
              style: context.font8.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                TextFormField(
                  controller: _replyController,
                  minLines: 2,
                  maxLines: 2,
                  style: context.font10.copyWith(
                    color: context.theme.textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: context.theme.cardColor,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.r12,
                      borderSide: BorderSide(color: context.theme.dividerColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.r12,
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                SizedBox(height: 8.sp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    TextButton(
                      onPressed: _cancelReply,
                      child: Text(
                        'cancel'.tr,
                        style: context.font10.copyWith(
                          color: context.theme.hintColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    SizedBox(
                      height: 30.sp,
                      width: 96.sp,
                      child: TextButton(
                        onPressed: _sendReply,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: AppRadius.r100Shape,
                        ),
                        child: Text(
                          'send_reply'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.font10.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
