class InventoryStatsModel {
  final int totalItems;
  final int activeItems;
  final int inactiveItems;
  final int pendingApprovalItems;
  final int rejectedItems;

  const InventoryStatsModel({
    this.totalItems = 0,
    this.activeItems = 0,
    this.inactiveItems = 0,
    this.pendingApprovalItems = 0,
    this.rejectedItems = 0,
  });

  factory InventoryStatsModel.fromEnvelope(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    final Map<String, dynamic> stats = data is Map<String, dynamic> ? data : const <String, dynamic>{};

    return InventoryStatsModel(
      totalItems: _parseInt(stats['totalItems']),
      activeItems: _parseInt(stats['activeItems']),
      inactiveItems: _parseInt(stats['inactiveItems']),
      pendingApprovalItems: _parseInt(stats['pendingApprovalItems']),
      rejectedItems: _parseInt(stats['rejectedItems']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
