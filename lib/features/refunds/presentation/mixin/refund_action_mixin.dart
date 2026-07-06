import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_action.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_reject_reason.dart';
import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin RefundActionMixin on GetxController {
  RefundsService get refundsService;

  RefundRequestModel? get selectedDetail;

  String? _actionLoadingId;
  String? get actionLoadingId => _actionLoadingId;

  void updateSelectedDetail(RefundRequestModel? detail);

  void upsertRefundRequest(RefundRequestModel request);

  Future<bool> approveSelected({String? comment, bool notifyCustomer = true}) async {
    final RefundRequestModel? detail = selectedDetail;
    if (detail == null) {
      return false;
    }

    return _runAction(
      detail.id,
      RefundActionRequestModel(
        action: RefundAction.approve,
        refundAmount: detail.requestedAmount,
        comment: comment,
        notifyCustomer: notifyCustomer,
      ),
    );
  }

  Future<bool> rejectSelected({
    required RefundRejectReason reason,
    String? comment,
    bool notifyCustomer = true,
  }) async {
    final RefundRequestModel? detail = selectedDetail;
    if (detail == null) {
      return false;
    }

    return _runAction(
      detail.id,
      RefundActionRequestModel(
        action: RefundAction.reject,
        reason: reason,
        comment: comment,
        notifyCustomer: notifyCustomer,
      ),
    );
  }

  Future<bool> _runAction(String id, RefundActionRequestModel request) async {
    _actionLoadingId = id;
    update();
    try {
      final RefundRequestModel? updated = await refundsService.runRefundAction(id: id, request: request);
      if (updated == null) {
        return false;
      }

      updateSelectedDetail(updated);
      upsertRefundRequest(updated);
      return true;
    } finally {
      _actionLoadingId = null;
      update();
    }
  }
}
