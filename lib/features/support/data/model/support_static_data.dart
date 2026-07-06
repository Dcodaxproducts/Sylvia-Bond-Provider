import 'package:sylvia_bond_provider/features/support/data/enum/support_action_type.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'help_topic_model.dart';
import 'support_data.dart';
import 'support_option_model.dart';

class SupportStaticData {
  SupportStaticData._();

  static const SupportData data = SupportData(
    helpTopics: <HelpTopicModel>[
      HelpTopicModel(
        id: 'account_approval',
        titleKey: 'help_account_approval',
        bodyKey: 'help_account_approval_body',
        icon: Iconsax.verify,
      ),
      HelpTopicModel(
        id: 'orders',
        titleKey: 'help_orders',
        bodyKey: 'help_orders_body',
        icon: Iconsax.shopping_cart,
      ),
      HelpTopicModel(
        id: 'payouts',
        titleKey: 'help_payouts',
        bodyKey: 'help_payouts_body',
        icon: Iconsax.wallet_money,
      ),
      HelpTopicModel(
        id: 'refunds',
        titleKey: 'help_refunds',
        bodyKey: 'help_refunds_body',
        icon: Iconsax.receipt_text,
      ),
    ],
    contactOptions: <SupportOptionModel>[
      SupportOptionModel(
        id: 'call',
        titleKey: 'call_support',
        subtitleKey: 'call_support_subtitle',
        actionType: SupportActionType.call,
      ),
      SupportOptionModel(
        id: 'chat',
        titleKey: 'live_chat',
        subtitleKey: 'live_chat_subtitle',
        actionType: SupportActionType.chat,
      ),
      SupportOptionModel(
        id: 'email',
        titleKey: 'email_us',
        subtitleKey: 'email_us_subtitle',
        actionType: SupportActionType.email,
      ),
    ],
  );
}
