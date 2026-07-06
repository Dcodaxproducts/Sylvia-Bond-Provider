import 'package:sylvia_bond_provider/features/support/data/model/models.dart';
import 'package:sylvia_bond_provider/features/support/domain/service/support_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SupportController extends GetxController implements GetxService {
  static SupportController get find => Get.find<SupportController>();

  final SupportService supportService;

  SupportController({required this.supportService});

  SupportData _data = SupportStaticData.data;
  SupportData get data => _data;

  List<HelpTopicModel> get helpTopics => _data.helpTopics;

  List<SupportOptionModel> get contactOptions => _data.contactOptions;

  bool _isLaunching = false;
  bool get isLaunching => _isLaunching;

  @override
  void onInit() {
    super.onInit();
    loadSupport();
  }

  void loadSupport() {
    _data = supportService.getSupportData();
    update();
  }

  Future<bool> callSupport() async {
    return _launch(supportService.callSupport);
  }

  Future<bool> openEmailDraft({required String subject, required String message}) async {
    final SupportEmailDraftModel draft = SupportEmailDraftModel(subject: subject, body: message);
    return _launch(() => supportService.openEmailDraft(draft));
  }

  Future<bool> _launch(Future<bool> Function() action) async {
    _isLaunching = true;
    update();
    try {
      final bool launched = await action();
      if (!launched) {
        AppDialog.showToast('support_action_failed'.tr, type: AppToastType.error);
      }
      return launched;
    } finally {
      _isLaunching = false;
      update();
    }
  }
}
