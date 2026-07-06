import 'help_topic_model.dart';
import 'support_option_model.dart';

class SupportData {
  final List<HelpTopicModel> helpTopics;
  final List<SupportOptionModel> contactOptions;

  const SupportData({required this.helpTopics, required this.contactOptions});
}
