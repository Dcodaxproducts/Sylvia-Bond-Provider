import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/assigned_order_model.dart';

class OrderActionResultModel {
  final String id;
  final String orderNumber;
  final String rawStatus;
  final AssignedOrderStatus status;

  const OrderActionResultModel({
    required this.id,
    required this.orderNumber,
    required this.rawStatus,
    required this.status,
  });

  factory OrderActionResultModel.fromJson(Map<String, dynamic> json) {
    final String rawStatus = _parseString(json['status'], AssignedOrderStatus.processing.apiValue);
    return OrderActionResultModel(
      id: _parseString(json['id'], ''),
      orderNumber: _parseString(json['orderNumber'], _parseString(json['orderId'], '')),
      rawStatus: rawStatus,
      status: AssignedOrderModel.parseStatus(rawStatus),
    );
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
