import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_status.dart';
import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/mixin/refund_action_mixin.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundsController extends GetxController with RefundActionMixin implements GetxService {
  static RefundsController get find => Get.find<RefundsController>();

  @override
  final RefundsService refundsService;

  RefundsController({required this.refundsService});

  RefundsData _data = const RefundsData.empty();
  RefundsData get data => _data;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool get isRefreshing => _isLoading && _hasLoaded;

  bool _isDetailLoading = false;
  bool get isDetailLoading => _isDetailLoading;

  RefundStatus _selectedStatus = RefundStatus.all;
  RefundStatus get selectedStatus => _selectedStatus;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  RefundRequestModel? _selectedDetail;
  @override
  RefundRequestModel? get selectedDetail => _selectedDetail;

  List<RefundRequestModel> get requests => _data.requests;

  RefundQueryModel get _query => RefundQueryModel(limit: 10, status: _selectedStatus, search: _searchQuery);

  @override
  void onInit() {
    super.onInit();
    loadRefunds();
  }

  Future<void> loadRefunds() async {
    _isLoading = true;
    update();
    try {
      _data = await refundsService.getRefundsData(query: _query);
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  Future<void> selectStatus(RefundStatus status) async {
    if (_selectedStatus == status) {
      return;
    }

    _selectedStatus = status;
    update();
    await loadRefunds();
  }

  Future<void> updateSearchQuery(String query) async {
    final String nextQuery = query.trim();
    final String? normalized = nextQuery.isEmpty ? null : nextQuery;
    if (_searchQuery == normalized) {
      return;
    }

    _searchQuery = normalized;
    update();
    await loadRefunds();
  }

  Future<void> loadRefundRequest(String id) async {
    _isDetailLoading = true;
    update();
    try {
      _selectedDetail = await refundsService.getRefundRequest(id);
    } finally {
      _isDetailLoading = false;
      update();
    }
  }

  @override
  void updateSelectedDetail(RefundRequestModel? detail) {
    _selectedDetail = detail;
  }

  @override
  void upsertRefundRequest(RefundRequestModel request) {
    _data = _data.copyWith(requests: _updatedRequests(request));
  }

  List<RefundRequestModel> _updatedRequests(RefundRequestModel updated) {
    bool replaced = false;
    final List<RefundRequestModel> nextRequests = _data.requests
        .map((RefundRequestModel request) {
          if (request.id == updated.id) {
            replaced = true;
            return updated;
          }
          return request;
        })
        .toList(growable: true);
    if (!replaced) {
      nextRequests.insert(0, updated);
    }
    return nextRequests;
  }
}
