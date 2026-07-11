import 'package:sylvia_bond_provider/features/documents/data/model/document_model.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/widgets/document_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentsListView extends StatelessWidget {
  const DocumentsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final DocumentsController controller = DocumentsController.find;
    final List<DocumentModel> documents = controller.availableDocuments;

    return RefreshIndicator(
      onRefresh: controller.loadDocuments,
      child: ListView.separated(
        key: const ValueKey<String>('documents_list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppPadding.screen.copyWith(top: 12.sp, bottom: 24.sp),
        itemCount: documents.length,
        separatorBuilder: (BuildContext context, int index) => SizedBox(height: 12.sp),
        itemBuilder: (BuildContext context, int index) => DocumentCard(document: documents[index]),
      ),
    );
  }
}
