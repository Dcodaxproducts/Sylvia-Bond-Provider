import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/widgets/document_status_badge.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/widgets/document_upload_sheet.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentCard extends StatelessWidget {
  final DocumentModel document;

  const DocumentCard({required this.document, super.key});

  @override
  Widget build(BuildContext context) {
    final DocumentsController controller = DocumentsController.find;
    final DocumentSubmissionModel? submission = document.submission;
    final bool isLoading =
        controller.submittingDocumentId == document.id ||
        (submission != null && controller.updatingSubmissionId == submission.id);

    return Container(
      key: ValueKey<String>('document_card_${document.id}'),
      width: double.infinity,
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44.sp,
                height: 44.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.r12,
                ),
                alignment: Alignment.center,
                child: Icon(Iconsax.document_text, size: 22.sp, color: AppColors.primary),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      document.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.font16.copyWith(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      (document.isRequired ? 'required_document' : 'optional_document').tr,
                      style: context.font12.copyWith(color: context.theme.hintColor),
                    ),
                  ],
                ),
              ),
              if (submission != null) ...<Widget>[
                SizedBox(width: 8.sp),
                DocumentStatusBadge(status: submission.status),
              ],
            ],
          ),
          SizedBox(height: 16.sp),
          SizedBox(
            width: double.infinity,
            height: 44.sp,
            child: PrimaryOutlineButton(
              key: ValueKey<String>('document_action_${document.id}'),
              text: submission == null ? 'upload_document' : 're_upload_document',
              icon: Icon(Iconsax.document_upload, size: 18.sp),
              isLoading: isLoading,
              onPressed: () => DocumentUploadSheet.show(document: document),
            ),
          ),
        ],
      ),
    );
  }
}
