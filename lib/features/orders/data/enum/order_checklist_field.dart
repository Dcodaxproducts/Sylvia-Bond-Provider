enum OrderChecklistField {
  itemsPacked('itemsPacked', 'items_packed'),
  giftMessageAttached('giftMessageAttached', 'gift_message_attached'),
  addressVerified('addressVerified', 'address_verified'),
  customerContactChecked('customerContactChecked', 'customer_contact_checked'),
  readyForCourier('readyForCourier', 'ready_for_courier');

  const OrderChecklistField(this.apiKey, this.labelKey);

  final String apiKey;
  final String labelKey;
}
