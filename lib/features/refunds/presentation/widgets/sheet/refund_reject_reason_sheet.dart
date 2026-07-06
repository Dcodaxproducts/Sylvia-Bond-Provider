import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_reject_reason.dart';
import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

typedef RefundRejectCallback = Future<void> Function(RefundRejectReason reason, String? comment);

class RefundRejectReasonSheet extends StatefulWidget {
  final List<RefundRejectReasonModel> reasons;
  final RefundRejectCallback onReject;

  const RefundRejectReasonSheet._({required this.reasons, required this.onReject});

  static Future<T?> show<T>({
    required List<RefundRejectReasonModel> reasons,
    required RefundRejectCallback onReject,
  }) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      builder: (_) => RefundRejectReasonSheet._(reasons: reasons, onReject: onReject),
    );
  }

  @override
  State<RefundRejectReasonSheet> createState() => _RefundRejectReasonSheetState();
}

class _RefundRejectReasonSheetState extends State<RefundRejectReasonSheet> {
  final TextEditingController _commentController = TextEditingController();
  late final ValueNotifier<RefundRejectReason> _selectedReason;

  @override
  void initState() {
    super.initState();
    _selectedReason = ValueNotifier<RefundRejectReason>(
      widget.reasons.isEmpty ? RefundRejectReason.other : widget.reasons.first.reason,
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _selectedReason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await widget.onReject(_selectedReason.value, _commentController.text);
  }

  @override
  Widget build(BuildContext context) {
    final List<RefundRejectReasonModel> reasons = widget.reasons.isEmpty
        ? RefundRejectReasonModel.defaults
        : widget.reasons;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.sp,
        right: 16.sp,
        top: 16.sp,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.sp,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 40.sp,
              height: 5.sp,
              decoration: BoxDecoration(color: context.theme.dividerColor, borderRadius: AppRadius.r4),
            ),
          ),
          SizedBox(height: 18.sp),
          Text('reject_refund'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 6.sp),
          Text(
            'reject_refund_subtitle'.tr,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 12.sp),
          ValueListenableBuilder<RefundRejectReason>(
            valueListenable: _selectedReason,
            builder: (BuildContext context, RefundRejectReason selectedReason, Widget? child) {
              return Column(
                children: reasons
                    .map((RefundRejectReasonModel reason) {
                      return RadioListTile<RefundRejectReason>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: reason.reason,
                        groupValue: selectedReason,
                        activeColor: AppColors.primary,
                        title: Text(
                          reason.labelKey.tr,
                          style: context.font14.copyWith(fontWeight: FontWeight.w400),
                        ),
                        onChanged: (RefundRejectReason? value) {
                          if (value != null) {
                            _selectedReason.value = value;
                          }
                        },
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
          SizedBox(height: 8.sp),
          CustomTextField(
            controller: _commentController,
            labelText: 'comment',
            hintText: 'refund_comment_hint',
            maxLines: 3,
            textInputAction: TextInputAction.newline,
          ),
          SizedBox(height: 20.sp),
          PrimaryButton(text: 'reject_refund', onPressed: _submit),
        ],
      ),
    );
  }
}
