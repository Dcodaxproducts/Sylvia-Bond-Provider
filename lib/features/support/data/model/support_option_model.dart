import '../enum/support_action_type.dart';

class SupportOptionModel {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final SupportActionType actionType;

  const SupportOptionModel({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.actionType,
  });

  factory SupportOptionModel.fromActionType(SupportActionType actionType) {
    return SupportOptionModel(
      id: actionType.id,
      titleKey: actionType.titleKey,
      subtitleKey: actionType.subtitleKey,
      actionType: actionType,
    );
  }
}
