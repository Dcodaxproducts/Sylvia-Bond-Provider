import 'package:sylvia_bond_provider/core/widgets/confirmation_sheet.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_reject_reason.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_status.dart';
import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/sheet/refund_reject_reason_sheet.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundDetailActions extends StatelessWidget {
  final RefundRequestModel refund;

  const RefundDetailActions({required this.refund, super.key});

  @override
  Widget build(BuildContext context) {
    if (refund.status != RefundStatus.requested) {
      return const SizedBox.shrink();
    }

    return GetBuilder<RefundsController>(
      builder: (RefundsController controller) {
        final bool isLoading = controller.actionLoadingId == refund.id;
        return Row(
          children: <Widget>[
            Expanded(
              child: PrimaryOutlineButton(
                text: 'reject_refund',
                isLoading: isLoading,
                onPressed: () => RefundRejectReasonSheet.show(
                  reasons: controller.data.rejectReasons,
                  onReject: (RefundRejectReason reason, String? comment) async {
                    AppNav.back();
                    await controller.rejectSelected(reason: reason, comment: comment);
                  },
                ),
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: PrimaryButton(
                text: 'approve_refund',
                isLoading: isLoading,
                onPressed: () => ConfirmationSheet.show(
                  title: 'approve_refund',
                  subtitle: 'approve_refund_confirmation',
                  actionText: 'approve',
                  onAccept: () async {
                    AppNav.back();
                    await controller.approveSelected(comment: 'Approved after provider review.');
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
