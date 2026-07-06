class OrderChecklistModel {
  final bool? itemsPacked;
  final bool? giftMessageAttached;
  final bool? addressVerified;
  final bool? customerContactChecked;
  final bool? readyForCourier;
  final List<String> customItems;

  const OrderChecklistModel({
    this.itemsPacked,
    this.giftMessageAttached,
    this.addressVerified,
    this.customerContactChecked,
    this.readyForCourier,
    this.customItems = const <String>[],
  });

  factory OrderChecklistModel.fromJson(Map<String, dynamic> json) {
    return OrderChecklistModel(
      itemsPacked: _parseBool(json['itemsPacked']),
      giftMessageAttached: _parseBool(json['giftMessageAttached']),
      addressVerified: _parseBool(json['addressVerified']),
      customerContactChecked: _parseBool(json['customerContactChecked']),
      readyForCourier: _parseBool(json['readyForCourier']),
      customItems: _parseStringList(json['customItems']),
    );
  }

  OrderChecklistModel copyWith({
    bool? itemsPacked,
    bool? giftMessageAttached,
    bool? addressVerified,
    bool? customerContactChecked,
    bool? readyForCourier,
    List<String>? customItems,
  }) {
    return OrderChecklistModel(
      itemsPacked: itemsPacked ?? this.itemsPacked,
      giftMessageAttached: giftMessageAttached ?? this.giftMessageAttached,
      addressVerified: addressVerified ?? this.addressVerified,
      customerContactChecked: customerContactChecked ?? this.customerContactChecked,
      readyForCourier: readyForCourier ?? this.readyForCourier,
      customItems: customItems ?? this.customItems,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (itemsPacked != null) 'itemsPacked': itemsPacked,
      if (giftMessageAttached != null) 'giftMessageAttached': giftMessageAttached,
      if (addressVerified != null) 'addressVerified': addressVerified,
      if (customerContactChecked != null) 'customerContactChecked': customerContactChecked,
      if (readyForCourier != null) 'readyForCourier': readyForCourier,
      if (customItems.isNotEmpty) 'customItems': customItems,
    };
  }

  static bool? _parseBool(dynamic value) => value is bool ? value : null;

  static List<String> _parseStringList(dynamic value) {
    if (value is! List<dynamic>) return const <String>[];
    return value.map((dynamic item) => item.toString()).toList(growable: false);
  }
}
