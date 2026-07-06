import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';

class OrderActionRequestModel {
  final String action;
  final AssignedOrderStatus? status;
  final String? reason;
  final String? comment;
  final String? note;
  final String? carrier;
  final String? trackingNumber;
  final String? estimatedDeliveryAt;
  final String? dispatchAt;
  final bool? notifyCustomer;

  const OrderActionRequestModel({
    required this.action,
    this.status,
    this.reason,
    this.comment,
    this.note,
    this.carrier,
    this.trackingNumber,
    this.estimatedDeliveryAt,
    this.dispatchAt,
    this.notifyCustomer,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'action': action,
      if (status != null) 'status': status!.actionApiValue,
      if (_hasValue(reason)) 'reason': reason,
      if (_hasValue(comment)) 'comment': comment,
      if (_hasValue(note)) 'note': note,
      if (_hasValue(carrier)) 'carrier': carrier,
      if (_hasValue(trackingNumber)) 'trackingNumber': trackingNumber,
      if (_hasValue(estimatedDeliveryAt)) 'estimatedDeliveryAt': estimatedDeliveryAt,
      if (_hasValue(dispatchAt)) 'dispatchAt': dispatchAt,
      if (notifyCustomer != null) 'notifyCustomer': notifyCustomer,
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
