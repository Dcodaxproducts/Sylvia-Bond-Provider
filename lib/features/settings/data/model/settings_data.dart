import 'package:sylvia_bond_provider/imports.dart';

import 'item_model.dart';
import 'privacy_info_model.dart';
import 'section_model.dart';

class SettingsData {
  final List<SectionModel> sections;
  final List<PrivacyInfoModel> privacySections;

  const SettingsData({required this.sections, required this.privacySections});

  SettingsData copyWith({List<SectionModel>? sections, List<PrivacyInfoModel>? privacySections}) {
    return SettingsData(
      sections: sections ?? this.sections,
      privacySections: privacySections ?? this.privacySections,
    );
  }
}

class SettingsStaticData {
  SettingsStaticData._();

  static const SettingsData data = SettingsData(
    sections: <SectionModel>[
      SectionModel(
        titleKey: 'account',
        items: <ItemModel>[
          ItemModel(
            id: 'profile',
            titleKey: 'profile',
            subtitleKey: 'update_your_details',
            icon: Iconsax.user,
          ),
          ItemModel(
            id: 'business_information',
            titleKey: 'business_information',
            subtitleKey: 'update_your_details',
            icon: Iconsax.briefcase,
          ),
          ItemModel(
            id: 'documents',
            titleKey: 'provider_documents',
            subtitleKey: 'provider_documents_subtitle',
            icon: Iconsax.document_text,
          ),
        ],
      ),
      SectionModel(
        titleKey: 'order',
        items: <ItemModel>[
          ItemModel(
            id: 'order_history',
            titleKey: 'order_history',
            subtitleKey: 'check_your_details',
            icon: Iconsax.receipt_text,
          ),
          ItemModel(
            id: 'performance_analytics',
            titleKey: 'performance_analytics',
            subtitleKey: 'check_your_analytics',
            icon: Iconsax.chart_2,
          ),
          ItemModel(
            id: 'refund_requests',
            titleKey: 'refund_requests',
            subtitleKey: 'refund_requests_subtitle',
            icon: Iconsax.receipt_text,
          ),
        ],
      ),
      SectionModel(
        titleKey: 'payouts',
        items: <ItemModel>[
          ItemModel(
            id: 'earnings',
            titleKey: 'earnings',
            subtitleKey: 'check_your_details',
            icon: Iconsax.wallet_money,
          ),
          ItemModel(
            id: 'payout_methods',
            titleKey: 'payout_methods',
            subtitleKey: 'update_your_details',
            icon: Iconsax.card,
          ),
        ],
      ),
      SectionModel(
        titleKey: 'notifications',
        items: <ItemModel>[
          ItemModel(id: 'email', titleKey: 'email', subtitleKey: 'update_your_details', icon: Iconsax.sms),
        ],
      ),
      SectionModel(
        titleKey: 'security',
        items: <ItemModel>[
          ItemModel(
            id: 'password',
            titleKey: 'password',
            subtitleKey: 'update_your_details',
            icon: Iconsax.lock,
          ),
        ],
      ),
      SectionModel(
        titleKey: 'support',
        items: <ItemModel>[
          ItemModel(
            id: 'ratings',
            titleKey: 'provider_ratings',
            subtitleKey: 'provider_ratings_subtitle',
            icon: Iconsax.star,
          ),
          ItemModel(
            id: 'chat',
            titleKey: 'provider_chat',
            subtitleKey: 'provider_chat_subtitle',
            icon: Iconsax.message,
          ),
          ItemModel(
            id: 'help_center',
            titleKey: 'help_center',
            subtitleKey: 'help_center_subtitle',
            icon: Iconsax.message_question,
          ),
          ItemModel(
            id: 'contact_us',
            titleKey: 'contact_support',
            subtitleKey: 'contact_support_subtitle',
            icon: Iconsax.call,
          ),
          ItemModel(
            id: 'privacy_policy',
            titleKey: 'privacy_policy',
            subtitleKey: 'update_your_details',
            icon: Iconsax.shield_tick,
          ),
        ],
      ),
    ],
    privacySections: <PrivacyInfoModel>[
      PrivacyInfoModel(
        titleKey: 'data_we_collect',
        bodyKey: 'data_we_collect_body',
        icon: Iconsax.document_text,
      ),
      PrivacyInfoModel(titleKey: 'service_delivery', bodyKey: 'service_delivery_body', icon: Iconsax.box),
      PrivacyInfoModel(
        titleKey: 'safety_security',
        bodyKey: 'safety_security_body',
        icon: Iconsax.shield_tick,
      ),
      PrivacyInfoModel(titleKey: 'payments', bodyKey: 'payments_privacy_body', icon: Iconsax.card),
    ],
  );
}
