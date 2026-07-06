import 'package:sylvia_bond_provider/imports.dart';

enum AssignedOrderStatus {
  all('all', 'ALL', null, Color(0xFF64748B), Color(0xFFF1F5F9)),
  pending('pending', 'PENDING', null, Color(0xFFD97706), Color(0xFFFFF2D7)),
  accepted('accepted', 'ACCEPTED', null, Color(0xFF0F766E), Color(0xFFE6FFFA)),
  processing('processing', 'PROCESSING', null, Color(0xFF2563EB), Color(0xFFE8F0FF)),
  packed('packed', 'PACKED', null, Color(0xFF4F46E5), Color(0xFFEEF2FF)),
  readyToFulfill(
    'ready_to_fulfill',
    'READY_TO_FULFILL',
    'READY_FOR_PICKUP',
    Color(0xFF0891B2),
    Color(0xFFE6F9FC),
  ),
  shipped('shipped', 'SHIPPED', null, Color(0xFF7C3AED), Color(0xFFF1EAFE)),
  outForDelivery('out_for_delivery', 'OUT_FOR_DELIVERY', null, Color(0xFF9333EA), Color(0xFFF5E8FF)),
  delivered('delivered', 'DELIVERED', null, Color(0xFF16A34A), Color(0xFFE8F8EE)),
  completed('completed', 'COMPLETED', null, Color(0xFF15803D), Color(0xFFE8F8EE)),
  cancelled('cancelled', 'CANCELLED', null, Color(0xFF475569), Color(0xFFF1F5F9)),
  rejected('rejected', 'REJECTED', null, Color(0xFFDC2626), Color(0xFFFEE2E2)),
  refundRequested('refund_requested', 'REFUND_REQUESTED', null, Color(0xFFB45309), Color(0xFFFFF7ED)),
  refundProcessing('refund_processing', 'REFUND_PROCESSING', null, Color(0xFF0369A1), Color(0xFFE0F2FE)),
  refunded('refunded', 'REFUNDED', null, Color(0xFF047857), Color(0xFFD1FAE5)),
  refundRejected('refund_rejected', 'REFUND_REJECTED', 'REFUNDED', Color(0xFFB91C1C), Color(0xFFFEE2E2));

  const AssignedOrderStatus(
    this.labelKey,
    this.apiValue,
    this._actionApiValue,
    this.foregroundColor,
    this.backgroundColor,
  );

  final String labelKey;
  final String apiValue;
  final String? _actionApiValue;
  final Color foregroundColor;
  final Color backgroundColor;

  static const List<AssignedOrderStatus> actionStatuses = <AssignedOrderStatus>[
    pending,
    accepted,
    processing,
    packed,
    readyToFulfill,
    shipped,
    outForDelivery,
    delivered,
    completed,
    cancelled,
    rejected,
    refunded,
  ];

  String get actionApiValue => _actionApiValue ?? apiValue;

  bool get isTerminal =>
      this == completed ||
      this == cancelled ||
      this == rejected ||
      this == refunded ||
      this == refundRejected;
}
