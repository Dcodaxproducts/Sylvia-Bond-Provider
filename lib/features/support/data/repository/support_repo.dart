import '../model/models.dart';

abstract class SupportRepo {
  SupportData getSupportData();

  Future<bool> launchExternalUri(Uri uri);
}
