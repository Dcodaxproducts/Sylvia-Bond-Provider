import 'package:sylvia_bond_provider/imports.dart';

enum SupportActionType {
  call('call', 'call_support', 'call_support_subtitle', Iconsax.call),
  chat('chat', 'live_chat', 'live_chat_subtitle', Iconsax.message),
  email('email', 'email_us', 'email_us_subtitle', Iconsax.sms);

  const SupportActionType(this.id, this.titleKey, this.subtitleKey, this.icon);

  final String id;
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
}
