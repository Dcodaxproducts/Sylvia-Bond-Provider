import 'package:sylvia_bond_provider/imports.dart';

enum NotificationType {
  birthdayReminder('birthday_reminder', 'BIRTHDAY_REMINDER', Iconsax.cake),
  giftDelivered('gift_delivered', 'GIFT_DELIVERED', Iconsax.gift),
  newContactAvailable('new_contact_available', 'NEW_CONTACT_AVAILABLE', Iconsax.user_add),
  promotional('promotional', 'PROMOTIONAL', Iconsax.discount_shape),
  broadcast('broadcast', 'BROADCAST', Iconsax.volume_high),
  system('system', 'SYSTEM', Iconsax.setting_2),
  security('security', 'SECURITY', Iconsax.security_safe),
  order('orders', 'ORDER', Iconsax.shopping_cart);

  const NotificationType(this.labelKey, this.apiValue, this.icon);

  final String labelKey;
  final String apiValue;
  final IconData icon;
}
