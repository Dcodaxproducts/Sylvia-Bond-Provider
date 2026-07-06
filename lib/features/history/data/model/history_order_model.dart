import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/data/model/history_value_parser.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryOrderModel {
  final String id;
  final String idKey;
  final String metaKey;
  final String amount;
  final IconData icon;
  final HistoryOrderStatus status;
  final String rawStatus;

  const HistoryOrderModel({
    this.id = '',
    required this.idKey,
    required this.metaKey,
    required this.amount,
    required this.icon,
    required this.status,
    this.rawStatus = '',
  });

  factory HistoryOrderModel.fromJson(Map<String, dynamic> json) {
    final String rawStatus = HistoryValueParser.stringValue(json['status'], fallback: 'PENDING');
    final HistoryOrderStatus status = parseStatus(rawStatus);
    final String currency = HistoryValueParser.stringValue(json['currency'], fallback: 'PKR');
    final dynamic amount = json['amount'] ?? json['totalPayout'] ?? json['total'] ?? json['totalAmount'];
    final Map<String, dynamic>? customer = json['customer'] is Map<String, dynamic>
        ? json['customer'] as Map<String, dynamic>
        : null;
    final String customerName = HistoryValueParser.stringValue(customer?['name']);
    final String createdAt = HistoryValueParser.stringValue(json['createdAt']);
    final String meta = <String>[
      createdAt,
      customerName,
    ].where((String value) => value.isNotEmpty).join(' • ');

    return HistoryOrderModel(
      id: HistoryValueParser.stringValue(json['id']),
      idKey: HistoryValueParser.stringValue(
        json['orderNumber'] ?? json['orderNo'] ?? json['id'],
        fallback: 'history_order',
      ),
      metaKey: meta.isEmpty ? 'history_order_meta' : meta,
      amount: HistoryValueParser.money(amount, currency: currency),
      icon: _iconForStatus(status),
      status: status,
      rawStatus: rawStatus,
    );
  }

  static HistoryOrderStatus parseStatus(String? value) {
    final String normalized = (value ?? '').trim().toUpperCase();
    if (normalized == HistoryOrderStatus.completed.apiValue || normalized == 'DELIVERED') {
      return HistoryOrderStatus.completed;
    }
    if (normalized == HistoryOrderStatus.cancelled.apiValue ||
        normalized == 'REJECTED' ||
        normalized == 'REFUNDED' ||
        normalized == 'REFUND_REJECTED') {
      return HistoryOrderStatus.cancelled;
    }
    if (normalized == HistoryOrderStatus.draft.apiValue) {
      return HistoryOrderStatus.draft;
    }
    return HistoryOrderStatus.pending;
  }

  static IconData _iconForStatus(HistoryOrderStatus status) {
    return switch (status) {
      HistoryOrderStatus.completed => Iconsax.tick_circle,
      HistoryOrderStatus.cancelled => Iconsax.close_circle,
      HistoryOrderStatus.draft => Iconsax.document,
      HistoryOrderStatus.all || HistoryOrderStatus.pending => Iconsax.clock,
    };
  }

  HistoryOrderModel copyWith({
    String? id,
    String? idKey,
    String? metaKey,
    String? amount,
    IconData? icon,
    HistoryOrderStatus? status,
    String? rawStatus,
  }) {
    return HistoryOrderModel(
      id: id ?? this.id,
      idKey: idKey ?? this.idKey,
      metaKey: metaKey ?? this.metaKey,
      amount: amount ?? this.amount,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
    );
  }
}
