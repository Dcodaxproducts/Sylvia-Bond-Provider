import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin PayoutPreviewMixin on GetxController {
  PayoutsService get payoutsService;

  PayoutMethodModel get selectedMethod;

  double parsePayoutAmount(String amount);

  PayoutPreviewModel? _payoutPreview;
  PayoutPreviewModel? get payoutPreview => _payoutPreview;

  bool _isPreviewLoading = false;
  bool get isPreviewLoading => _isPreviewLoading;

  int _previewRequestId = 0;

  Future<void> previewPayoutAmount(String amount) async {
    final double amountValue = parsePayoutAmount(amount);
    final String payoutMethodId = selectedMethod.id;
    _previewRequestId++;
    final int requestId = _previewRequestId;

    if (amountValue <= 0 || payoutMethodId.isEmpty) {
      _payoutPreview = null;
      _isPreviewLoading = false;
      update();
      return;
    }

    _isPreviewLoading = true;
    update();

    final PayoutPreviewModel? preview = await payoutsService.previewPayout(
      query: PayoutPreviewQueryModel(amount: amountValue, payoutMethodId: payoutMethodId),
    );
    if (requestId != _previewRequestId) return;

    _payoutPreview = preview;
    _isPreviewLoading = false;
    update();
  }

  void clearPayoutPreview() {
    _previewRequestId++;
    _payoutPreview = null;
    _isPreviewLoading = false;
    update();
  }
}
