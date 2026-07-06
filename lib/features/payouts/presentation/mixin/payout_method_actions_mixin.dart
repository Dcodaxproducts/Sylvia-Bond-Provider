import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin PayoutMethodActionsMixin on GetxController {
  PayoutsService get payoutsService;

  PayoutData get data;

  void setPayoutData(PayoutData data);

  void setSelectedMethodId(String id);

  void syncSelectedMethod();

  PayoutMethodModel payoutMethodById(String id);

  PayoutMethodModel? _payoutMethodDetail;
  PayoutMethodModel? get payoutMethodDetail => _payoutMethodDetail;

  bool _isPayoutMethodActionLoading = false;
  bool get isPayoutMethodActionLoading => _isPayoutMethodActionLoading;

  Future<void> loadPayoutMethodDetail(String id) async {
    _payoutMethodDetail = payoutMethodById(id);
    update();

    final PayoutMethodModel? method = await payoutsService.getPayoutMethod(id);
    if (method == null || method.id.isEmpty) return;

    _payoutMethodDetail = method;
    _replaceMethod(method);
    update();
  }

  Future<bool> makePayoutMethodDefault(String id) async {
    _isPayoutMethodActionLoading = true;
    update();

    final PayoutMethodModel? method = await payoutsService.setDefaultPayoutMethod(id);
    _isPayoutMethodActionLoading = false;
    if (method == null || method.id.isEmpty) {
      update();
      return false;
    }

    final List<PayoutMethodModel> methods = data.methods
        .map((PayoutMethodModel item) {
          return item.id == method.id ? method.copyWith(isPrimary: true) : item.copyWith(isPrimary: false);
        })
        .toList(growable: false);
    setPayoutData(data.copyWith(methods: methods));
    setSelectedMethodId(method.id);
    _payoutMethodDetail = method.copyWith(isPrimary: true);
    update();
    return true;
  }

  Future<bool> verifySavedPayoutMethod(String id) async {
    _isPayoutMethodActionLoading = true;
    update();

    final PayoutMethodModel? method = await payoutsService.verifyPayoutMethod(
      id: id,
      request: const PayoutMethodVerifyRequestModel(verificationMethod: 'MANUAL'),
    );
    _isPayoutMethodActionLoading = false;
    if (method == null || method.id.isEmpty) {
      update();
      return false;
    }

    _replaceMethod(method.copyWith(isVerified: true));
    _payoutMethodDetail = method.copyWith(isVerified: true);
    update();
    return true;
  }

  Future<bool> updateSavedPayoutMethod({
    required String id,
    String? accountHolderName,
    String? bankName,
    bool? isActive,
  }) async {
    _isPayoutMethodActionLoading = true;
    update();

    final PayoutMethodModel? method = await payoutsService.updatePayoutMethod(
      id: id,
      request: PayoutMethodUpdateRequestModel(
        accountHolderName: accountHolderName,
        bankName: bankName,
        isActive: isActive,
      ),
    );
    _isPayoutMethodActionLoading = false;
    if (method == null || method.id.isEmpty) {
      update();
      return false;
    }

    _replaceMethod(method);
    _payoutMethodDetail = method;
    update();
    return true;
  }

  Future<bool> deleteSavedPayoutMethod(String id) async {
    _isPayoutMethodActionLoading = true;
    update();

    final bool deleted = await payoutsService.deletePayoutMethod(id);
    _isPayoutMethodActionLoading = false;
    if (!deleted) {
      update();
      return false;
    }

    setPayoutData(
      data.copyWith(
        methods: data.methods.where((PayoutMethodModel method) => method.id != id).toList(growable: false),
      ),
    );
    _payoutMethodDetail = null;
    syncSelectedMethod();
    update();
    return true;
  }

  void _replaceMethod(PayoutMethodModel method) {
    setPayoutData(
      data.copyWith(
        methods: data.methods
            .map((PayoutMethodModel item) => item.id == method.id ? method : item)
            .toList(growable: false),
      ),
    );
  }
}
