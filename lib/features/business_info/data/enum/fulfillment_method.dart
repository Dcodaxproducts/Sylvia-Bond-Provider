import 'package:sylvia_bond_provider/imports.dart';

enum FulfillmentMethod {
  pickup('PICKUP', 'pickup', 'pickup_subtitle', Iconsax.shop),
  delivery('DELIVERY', 'delivery', 'delivery_subtitle', Iconsax.truck_fast);

  const FulfillmentMethod(this.apiValue, this.labelKey, this.subtitleKey, this.icon);

  final String apiValue;
  final String labelKey;
  final String subtitleKey;
  final IconData icon;
}
