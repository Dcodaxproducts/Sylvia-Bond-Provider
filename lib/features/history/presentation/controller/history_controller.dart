import 'package:sylvia_bond_provider/features/history/data/enum/history_analytics_range.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_sort_option.dart';
import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/features/history/domain/service/history_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryController extends GetxController implements GetxService {
  static HistoryController get find => Get.find<HistoryController>();

  final HistoryService historyService;

  HistoryController({required this.historyService});

  HistoryData _data = HistoryData.empty();
  HistoryData get data => _data;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool get isRefreshing => _isLoading && _hasLoaded;

  String? _exportCsv;
  String? get exportCsv => _exportCsv;

  HistoryOrderStatus _selectedStatus = HistoryOrderStatus.all;
  HistoryOrderStatus get selectedStatus => _selectedStatus;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  DateTime? _fromDate;
  DateTime? get fromDate => _fromDate;

  DateTime? _toDate;
  DateTime? get toDate => _toDate;

  HistorySortOption? _selectedSortOption;
  HistorySortOption? get selectedSortOption => _selectedSortOption;

  HistoryAnalyticsRange _selectedAnalyticsRange = HistoryAnalyticsRange.thisWeek;
  HistoryAnalyticsRange get selectedAnalyticsRange => _selectedAnalyticsRange;

  List<HistoryOrderModel> get visibleOrders => _data.orders;

  HistoryQueryModel get _historyQuery => HistoryQueryModel(
    limit: 10,
    status: _selectedStatus,
    search: _searchQuery,
    fromDate: _formatQueryDate(_fromDate),
    toDate: _formatQueryDate(_toDate),
    sortBy: _selectedSortOption?.sortBy,
    sortOrder: _selectedSortOption?.sortOrder,
  );

  HistoryAnalyticsQueryModel get _performanceQuery =>
      HistoryAnalyticsQueryModel(range: _selectedAnalyticsRange.performanceRange);

  HistoryAnalyticsQueryModel get _revenueQuery =>
      HistoryAnalyticsQueryModel(range: _selectedAnalyticsRange.revenueRange);

  HistoryExportQueryModel get _exportQuery => HistoryExportQueryModel(
    status: _selectedStatus,
    fromDate: _formatQueryDate(_fromDate),
    toDate: _formatQueryDate(_toDate),
  );

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    await _loadData(
      () => historyService.getHistoryData(
        historyQuery: _historyQuery,
        performanceQuery: _performanceQuery,
        revenueQuery: _revenueQuery,
      ),
    );
  }

  Future<void> loadOrders() async {
    await _loadData(() => historyService.getOrderHistoryData(historyQuery: _historyQuery, fallback: _data));
  }

  Future<void> loadAnalytics() async {
    await _loadData(
      () => historyService.getAnalyticsData(
        performanceQuery: _performanceQuery,
        revenueQuery: _revenueQuery,
        fallback: _data,
      ),
    );
  }

  Future<String?> exportOrders({HistoryExportQueryModel? query}) async {
    _exportCsv = await historyService.exportOrders(query: query ?? _exportQuery);
    update();
    return _exportCsv;
  }

  Future<void> selectStatus(HistoryOrderStatus status) async {
    if (_selectedStatus == status) {
      return;
    }

    _selectedStatus = status;
    update();
    await loadOrders();
  }

  Future<void> updateSearchQuery(String query) async {
    final String nextQuery = query.trim();
    final String? normalized = nextQuery.isEmpty ? null : nextQuery;
    if (_searchQuery == normalized) {
      return;
    }

    _searchQuery = normalized;
    update();
    await loadOrders();
  }

  Future<void> selectSortOption(HistorySortOption option) async {
    if (_selectedSortOption == option) {
      return;
    }

    _selectedSortOption = option;
    update();
    await loadOrders();
  }

  Future<void> setDateRange({DateTime? fromDate, DateTime? toDate}) async {
    if (_fromDate == fromDate && _toDate == toDate) {
      return;
    }

    _fromDate = fromDate;
    _toDate = toDate;
    update();
    await loadOrders();
  }

  Future<void> clearDateRange() async {
    if (_fromDate == null && _toDate == null) {
      return;
    }

    _fromDate = null;
    _toDate = null;
    update();
    await loadOrders();
  }

  Future<void> resetOrderFilters() async {
    final bool hasChanges =
        _selectedStatus != HistoryOrderStatus.all ||
        _searchQuery != null ||
        _fromDate != null ||
        _toDate != null ||
        _selectedSortOption != null;
    if (!hasChanges) {
      return;
    }

    _selectedStatus = HistoryOrderStatus.all;
    _searchQuery = null;
    _fromDate = null;
    _toDate = null;
    _selectedSortOption = null;
    update();
    await loadOrders();
  }

  Future<void> selectAnalyticsRange(HistoryAnalyticsRange range) async {
    if (_selectedAnalyticsRange == range) {
      return;
    }

    _selectedAnalyticsRange = range;
    update();
    await loadAnalytics();
  }

  Future<void> _loadData(Future<HistoryData> Function() request) async {
    _isLoading = true;
    update();
    try {
      _data = await request();
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  String? _formatQueryDate(DateTime? date) {
    return date?.toUtc().toIso8601String();
  }
}
