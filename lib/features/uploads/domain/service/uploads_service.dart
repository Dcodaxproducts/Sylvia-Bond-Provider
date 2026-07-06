import '../../data/model/models.dart';

abstract class UploadsService {
  Future<UploadResultModel?> uploadFile(UploadFileModel file);
}
