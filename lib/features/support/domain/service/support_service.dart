import '../../data/model/models.dart';

abstract class SupportService {
  SupportData getSupportData();

  Future<bool> callSupport();

  Future<bool> openEmailDraft(SupportEmailDraftModel draft);
}
