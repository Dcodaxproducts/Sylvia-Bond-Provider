import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/widgets/documents_list_view.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  @override
  void initState() {
    super.initState();
    DocumentsController.find.loadDocuments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('provider_documents_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'provider_documents', onBack: AppNav.back),
      body: GetBuilder<DocumentsController>(
        autoRemove: false,
        builder: (DocumentsController controller) {
          if (controller.isInitialLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('documents_initial_shimmer'),
              cardCount: 4,
            );
          }

          if (controller.availableDocuments.isEmpty) {
            return EmptyStateWidget(
              key: const ValueKey<String>('documents_empty_state'),
              icon: Iconsax.document_text,
              title: 'no_provider_documents',
              subtitle: 'no_provider_documents_subtitle',
              actionText: 'retry',
              actionKey: const ValueKey<String>('documents_retry_button'),
              onAction: controller.loadDocuments,
            );
          }

          return const DocumentsListView();
        },
      ),
    );
  }
}
