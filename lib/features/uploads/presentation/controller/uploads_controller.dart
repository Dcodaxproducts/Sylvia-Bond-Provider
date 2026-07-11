import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_picker_item_status.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class UploadsController extends GetxController implements GetxService {
  static UploadsController get find => Get.find<UploadsController>();

  final UploadsService uploadsService;

  UploadsController({required this.uploadsService});

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  final Map<String, List<UploadPickerItemModel>> _pickerItemsById = <String, List<UploadPickerItemModel>>{};

  List<UploadPickerItemModel> itemsFor(String pickerId) {
    return List<UploadPickerItemModel>.unmodifiable(
      _pickerItemsById[pickerId] ?? const <UploadPickerItemModel>[],
    );
  }

  List<String> uploadedUrlsFor(String pickerId) {
    return itemsFor(pickerId)
        .where((UploadPickerItemModel item) => item.isUploaded)
        .map((UploadPickerItemModel item) => item.publicUrl)
        .toList(growable: false);
  }

  bool canAddFiles({required String pickerId, required int maxFiles}) {
    return itemsFor(pickerId).length < maxFiles;
  }

  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    _isUploading = true;
    update();
    final UploadResultModel? result = await uploadsService.uploadFile(file);
    _isUploading = false;
    update();
    return result;
  }

  Future<UploadPickerItemModel?> addPickedFile({
    required String pickerId,
    required int maxFiles,
    required UploadFileModel file,
  }) async {
    if (!canAddFiles(pickerId: pickerId, maxFiles: maxFiles)) {
      return null;
    }

    final String itemId = '$pickerId-${itemsFor(pickerId).length}-${file.fileName}';
    final UploadPickerItemModel uploadingItem = UploadPickerItemModel(
      id: itemId,
      fileName: file.fileName,
      contentType: file.contentType,
      bytes: file.bytes,
      status: UploadPickerItemStatus.uploading,
    );
    _appendPickerItem(pickerId, uploadingItem);
    update();

    final UploadResultModel? result = await uploadsService.uploadFile(file);
    final UploadPickerItemModel completedItem = result == null
        ? uploadingItem.copyWith(status: UploadPickerItemStatus.failed, errorKey: file.folder.failureKey)
        : uploadingItem.copyWith(status: UploadPickerItemStatus.uploaded, publicUrl: result.publicUrl);
    _replacePickerItem(pickerId, completedItem);
    update();
    return completedItem;
  }

  void removePickedFile({required String pickerId, required String itemId}) {
    final List<UploadPickerItemModel> current = List<UploadPickerItemModel>.from(itemsFor(pickerId));
    current.removeWhere((UploadPickerItemModel item) => item.id == itemId);
    _pickerItemsById[pickerId] = current;
    update();
  }

  void clearPickedFiles(String pickerId) {
    _pickerItemsById.remove(pickerId);
    update();
  }

  void _appendPickerItem(String pickerId, UploadPickerItemModel item) {
    final List<UploadPickerItemModel> current = List<UploadPickerItemModel>.from(itemsFor(pickerId));
    current.add(item);
    _pickerItemsById[pickerId] = current;
  }

  void _replacePickerItem(String pickerId, UploadPickerItemModel item) {
    final List<UploadPickerItemModel> current = List<UploadPickerItemModel>.from(itemsFor(pickerId));
    final int index = current.indexWhere((UploadPickerItemModel currentItem) => currentItem.id == item.id);
    if (index == -1) return;
    current[index] = item;
    _pickerItemsById[pickerId] = current;
  }
}
