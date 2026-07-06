import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/mixin/payout_method_actions_mixin.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/mixin/payout_preview_mixin.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutsController extends GetxController
    with PayoutPreviewMixin, PayoutMethodActionsMixin
    implements GetxService {
  static PayoutsController get find => Get.find<PayoutsController>();

  @override
  final PayoutsService payoutsService;
  final String Function() _createIdempotencyKey;

  PayoutsController({required this.payoutsService, String Function()? createIdempotencyKey})
    : _createIdempotencyKey = createIdempotencyKey ?? _defaultIdempotencyKey;

  PayoutData _data = PayoutData.empty();
  @override
  PayoutData get data => _data;

  String _selectedMethodId = '';
  String get selectedMethodId => _selectedMethodId;

  PayoutStatus _historyFilter = PayoutStatus.all;
  PayoutStatus get historyFilter => _historyFilter;

  String _lastRequestedAmount = PayoutData.empty().availableForPayout;
  String get lastRequestedAmount => _lastRequestedAmount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool _isRequestingPayout = false;
  bool get isRequestingPayout => _isRequestingPayout;

  bool _isSavingPayoutMethod = false;
  bool get isSavingPayoutMethod => _isSavingPayoutMethod;

  bool get hasPayoutMethods => _data.methods.isNotEmpty;

  @override
  PayoutMethodModel get selectedMethod {
    if (_data.methods.isEmpty) {
      return PayoutMethodModel.empty();
    }

    return _data.methods.firstWhere(
      (PayoutMethodModel method) => method.id == _selectedMethodId,
      orElse: () => _data.methods.first,
    );
  }

  List<PayoutHistoryModel> get visibleHistory {
    if (_historyFilter == PayoutStatus.all) {
      return _data.history;
    }

    return _data.history
        .where((PayoutHistoryModel payout) => payout.status == _historyFilter)
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    loadPayouts();
  }

  Future<void> loadPayouts({PayoutQueryModel query = const PayoutQueryModel(limit: 5)}) async {
    _isLoading = true;
    update();

    try {
      _data = await payoutsService.getPayoutData(query: query);
      _syncSelectedMethod();
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  void selectMethod(String id) {
    if (id.isEmpty) {
      return;
    }
    if (_selectedMethodId == id) {
      return;
    }

    _selectedMethodId = id;
    update();
  }

  void selectHistoryFilter(PayoutStatus status) {
    if (_historyFilter == status) {
      return;
    }

    _historyFilter = status;
    update();
  }

  @override
  PayoutMethodModel payoutMethodById(String id) {
    if (id.isEmpty || _data.methods.isEmpty) {
      return PayoutMethodModel.empty();
    }
    return _data.methods.firstWhere(
      (PayoutMethodModel method) => method.id == id,
      orElse: () => _data.methods.first,
    );
  }

  @override
  void setPayoutData(PayoutData data) {
    _data = data;
  }

  @override
  void setSelectedMethodId(String id) {
    _selectedMethodId = id;
  }

  @override
  void syncSelectedMethod() {
    _syncSelectedMethod();
  }

  Future<bool> requestPayout(String amount) async {
    final double amountValue = parsePayoutAmount(amount);
    if (amountValue <= 0 || selectedMethod.id.isEmpty) {
      return false;
    }

    _isRequestingPayout = true;
    update();

    final PayoutHistoryModel? payout = await payoutsService.requestPayout(
      request: PayoutRequestModel(
        amount: amountValue,
        payoutMethodId: selectedMethod.id,
        idempotencyKey: _createIdempotencyKey(),
      ),
    );

    _isRequestingPayout = false;
    if (payout == null) {
      update();
      return false;
    }

    _lastRequestedAmount = payout.amount;
    _data = _data.copyWith(
      history: <PayoutHistoryModel>[
        payout,
        ..._data.history.where((PayoutHistoryModel item) => item.idKey != payout.idKey),
      ],
    );
    update();
    return true;
  }

  Future<bool> createBankAccount(BankAccountRequestModel request) async {
    _isSavingPayoutMethod = true;
    update();

    final PayoutMethodModel? method = await payoutsService.createBankAccount(request: request);

    _isSavingPayoutMethod = false;
    if (method == null || method.id.isEmpty) {
      update();
      return false;
    }

    _selectedMethodId = method.id;
    _data = _data.copyWith(
      methods: <PayoutMethodModel>[
        method,
        ..._data.methods.where((PayoutMethodModel item) => item.id != method.id),
      ],
    );
    update();
    return true;
  }

  void _syncSelectedMethod() {
    if (_data.methods.isEmpty) {
      _selectedMethodId = '';
      return;
    }

    final bool selectedStillExists = _data.methods.any(
      (PayoutMethodModel method) => method.id == _selectedMethodId,
    );
    if (selectedStillExists) {
      return;
    }

    _selectedMethodId = _data.methods
        .firstWhere((PayoutMethodModel method) => method.isPrimary, orElse: () => _data.methods.first)
        .id;
  }

  @override
  double parsePayoutAmount(String amount) {
    return double.tryParse(amount.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
  }

  static String _defaultIdempotencyKey() {
    return 'provider_payout_${DateTime.now().microsecondsSinceEpoch}';
  }
}
