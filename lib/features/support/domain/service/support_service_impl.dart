import '../../data/model/models.dart';
import '../../data/repository/support_repo.dart';
import 'support_service.dart';

class SupportServiceImpl implements SupportService {
  final SupportRepo supportRepo;

  const SupportServiceImpl({required this.supportRepo});

  @override
  SupportData getSupportData() => supportRepo.getSupportData();

  @override
  Future<bool> callSupport() async {
    return supportRepo.launchExternalUri(Uri(scheme: 'tel', path: '+155501234567'));
  }

  @override
  Future<bool> openEmailDraft(SupportEmailDraftModel draft) async {
    return supportRepo.launchExternalUri(draft.toUri());
  }
}
