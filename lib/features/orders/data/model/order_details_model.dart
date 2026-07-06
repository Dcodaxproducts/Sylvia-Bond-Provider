import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/assigned_order_model.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/order_customer_model.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/order_detail_item_model.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/order_timeline_step_model.dart';

class OrderDetailsModel {
  final String id;
  final String idKey;
  final String placedAtKey;
  final OrderCustomerModel customer;
  final AssignedOrderStatus status;
  final String rawStatus;
  final List<OrderTimelineStepModel> timeline;
  final List<OrderDetailItemModel> items;
  final String subtotal;
  final String shipping;
  final String total;

  const OrderDetailsModel({
    this.id = '',
    required this.idKey,
    required this.placedAtKey,
    required this.customer,
    required this.status,
    this.rawStatus = '',
    required this.timeline,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    final String currency = _parseString(json['currency'], r'$');
    final String rawStatus = _parseString(json['status'], AssignedOrderStatus.pending.apiValue);
    final dynamic customer = json['customer'];
    final List<Map<String, dynamic>> rawItems = _parseMapList(json['items']);

    return OrderDetailsModel(
      id: _parseString(json['id'], _parseString(json['orderId'], 'order')),
      idKey: _parseString(json['orderNumber'], _parseString(json['id'], 'order')),
      placedAtKey: _parseString(json['createdAt'], 'order_detail_placed_at'),
      customer: customer is Map<String, dynamic>
          ? OrderCustomerModel.fromJson(customer)
          : const OrderCustomerModel(nameKey: 'customer', metaKey: ''),
      status: AssignedOrderModel.parseStatus(rawStatus),
      rawStatus: rawStatus,
      timeline: const <OrderTimelineStepModel>[],
      items: rawItems.map(OrderDetailItemModel.fromJson).toList(growable: false),
      subtotal: _formatMoney(json['subtotal'], currency),
      shipping: _formatMoney(json['shipping'], currency),
      total: _formatMoney(json['total'] ?? json['totalPayout'], currency),
    );
  }

  OrderDetailsModel copyWith({
    String? id,
    String? idKey,
    String? placedAtKey,
    OrderCustomerModel? customer,
    AssignedOrderStatus? status,
    String? rawStatus,
    List<OrderTimelineStepModel>? timeline,
    List<OrderDetailItemModel>? items,
    String? subtotal,
    String? shipping,
    String? total,
  }) {
    return OrderDetailsModel(
      id: id ?? this.id,
      idKey: idKey ?? this.idKey,
      placedAtKey: placedAtKey ?? this.placedAtKey,
      customer: customer ?? this.customer,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      timeline: timeline ?? this.timeline,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shipping: shipping ?? this.shipping,
      total: total ?? this.total,
    );
  }

  static List<Map<String, dynamic>> _parseMapList(dynamic value) {
    if (value is! List<dynamic>) return const <Map<String, dynamic>>[];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _formatMoney(dynamic amount, String currency) {
    return '$currency ${_parseDouble(amount).toStringAsFixed(2)}';
  }
}
