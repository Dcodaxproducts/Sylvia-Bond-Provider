import 'package:url_launcher/url_launcher.dart';

import '../model/models.dart';
import 'support_repo.dart';

class SupportRepoImpl implements SupportRepo {
  const SupportRepoImpl();

  @override
  SupportData getSupportData() => SupportStaticData.data;

  @override
  Future<bool> launchExternalUri(Uri uri) async {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
