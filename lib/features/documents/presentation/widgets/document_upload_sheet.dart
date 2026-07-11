import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentUploadSheet extends StatefulWidget {
  final DocumentModel document;
  final String pickerId;

  const DocumentUploadSheet._({required this.document, required this.pickerId});

  static Future<T?> show<T>({required DocumentModel document}) async {
    final BuildContext context = Get.context!;
    final UploadsController uploadsController = UploadsController.find;
    final String pickerId = 'provider_document_${document.id}';
    uploadsController.clearPickedFiles(pickerId);

    try {
      return await showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: context.theme.scaffoldBackgroundColor,
        shape: AppRadius.r24Shape,
        clipBehavior: Clip.antiAlias,
        builder: (BuildContext context) => DocumentUploadSheet._(document: document, pickerId: pickerId),
      );
    } finally {
      if (Get.isRegistered<UploadsController>()) {
        uploadsController.clearPickedFiles(pickerId);
      }
    }
  }

  @override
  State<DocumentUploadSheet> createState() => _DocumentUploadSheetState();
}

class _DocumentUploadSheetState extends State<DocumentUploadSheet> {
  final ValueNotifier<List<String>> _uploadedUrls = ValueNotifier<List<String>>(<String>[]);

  @override
  void dispose() {
    _uploadedUrls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DocumentsController>(
      autoRemove: false,
      builder: (DocumentsController controller) {
        final DocumentSubmissionModel? submission = widget.document.submission;
        final bool isLoading =
            controller.submittingDocumentId == widget.document.id ||
            (submission != null && controller.updatingSubmissionId == submission.id);

        return SingleChildScrollView(
          key: ValueKey<String>('document_upload_sheet_${widget.document.id}'),
          padding: EdgeInsets.only(
            left: 16.sp,
            top: 12.sp,
            right: 16.sp,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16.sp,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40.sp,
                  height: 4.sp,
                  decoration: BoxDecoration(color: context.theme.dividerColor, borderRadius: AppRadius.r100),
                ),
              ),
              SizedBox(height: 20.sp),
              Text(
                (submission == null ? 'upload_document' : 're_upload_document').tr,
                style: context.font20.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 4.sp),
              Text(widget.document.name, style: context.font14.copyWith(color: context.theme.hintColor)),
              SizedBox(height: 20.sp),
              UploadPicker(
                pickerId: widget.pickerId,
                folder: UploadFolder.providerDocuments,
                titleKey: 'select_document_file',
                subtitleKey: 'supported_document_files',
                maxFiles: 1,
                onChanged: _onFilesChanged,
              ),
              SizedBox(height: 20.sp),
              ValueListenableBuilder<List<String>>(
                valueListenable: _uploadedUrls,
                builder: (BuildContext context, List<String> uploadedUrls, Widget? child) {
                  return SizedBox(
                    width: double.infinity,
                    height: 48.sp,
                    child: PrimaryButton(
                      key: ValueKey<String>('document_submit_${widget.document.id}'),
                      text: submission == null ? 'submit_document' : 're_upload_document',
                      icon: Icon(Iconsax.document_upload, size: 18.sp),
                      isLoading: isLoading,
                      onPressed: uploadedUrls.isEmpty ? null : _submit,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onFilesChanged(List<String> urls) {
    _uploadedUrls.value = List<String>.unmodifiable(urls);
  }

  Future<void> _submit() async {
    final List<String> uploadedUrls = _uploadedUrls.value;
    if (uploadedUrls.isEmpty) return;

    final DocumentsController controller = DocumentsController.find;
    final DocumentSubmissionModel? submission = widget.document.submission;
    final bool succeeded = submission == null
        ? await controller.submitDocument(
            SubmitDocumentRequestModel(documentId: widget.document.id, fileUrl: uploadedUrls.single),
          )
        : await controller.updateDocument(submissionId: submission.id, fileUrl: uploadedUrls.single);
    if (succeeded) AppNav.back();
  }
}
