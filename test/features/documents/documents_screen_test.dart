import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/documents/data/enum/document_status.dart';
import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/view/documents_screen.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/widgets/document_upload_sheet.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel filePickerChannel = MethodChannel('miguelruivo.flutter.plugins.filepicker');

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(filePickerChannel, (MethodCall call) async {
      if (call.method != 'custom') return null;
      return <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'license.pdf',
          'path': '/tmp/license.pdf',
          'bytes': Uint8List.fromList(<int>[37, 80, 68, 70]),
          'size': 4,
        },
      ];
    });
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(filePickerChannel, null);
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('documents UI keeps screen orchestration and widget ownership separated', () {
    final List<String> expectedFiles = <String>[
      'lib/features/documents/presentation/view/documents_screen.dart',
      'lib/features/documents/presentation/widgets/document_card.dart',
      'lib/features/documents/presentation/widgets/document_status_badge.dart',
      'lib/features/documents/presentation/widgets/document_upload_sheet.dart',
      'lib/features/documents/presentation/widgets/documents_list_view.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String screenSource = File(
      'lib/features/documents/presentation/view/documents_screen.dart',
    ).readAsStringSync();
    final String sheetSource = File(
      'lib/features/documents/presentation/widgets/document_upload_sheet.dart',
    ).readAsStringSync();

    expect(screenSource, contains('Scaffold('));
    expect(screenSource, contains('AppRouteAppBar'));
    expect(screenSource, isNot(contains('showModalBottomSheet')));
    expect(screenSource, isNot(contains('Get.to')));
    expect(sheetSource, contains('static Future'));
    expect(sheetSource, contains('showModalBottomSheet'));
    expect(sheetSource, contains('UploadPicker'));
    expect(sheetSource, contains('DocumentsController.find'));
    expect(sheetSource, contains('SubmitDocumentRequestModel'));
  });

  test('controller keeps unsubmitted definitions visible after the first submission', () async {
    final _FakeDocumentsService service = _FakeDocumentsService(
      definitions: const <DocumentModel>[
        DocumentModel(id: 'doc-1', name: 'Business License', isRequired: true),
        DocumentModel(id: 'doc-2', name: 'Tax Certificate'),
      ],
    );
    final DocumentsController controller = DocumentsController(documentsService: service);

    await controller.loadDocuments();
    expect(controller.availableDocuments, hasLength(2));

    await controller.submitDocument(
      const SubmitDocumentRequestModel(
        documentId: 'doc-1',
        fileUrl: 'https://cdn.example.com/provider-documents/license.pdf',
      ),
    );

    expect(controller.availableDocuments, hasLength(2));
    expect(controller.availableDocuments.first.submission?.status, DocumentStatus.pending);
    expect(controller.availableDocuments.last.id, 'doc-2');
  });

  testWidgets('documents screen shows shimmer while both document requests load', (
    WidgetTester tester,
  ) async {
    final Completer<void> loadGate = Completer<void>();
    final _FakeDocumentsService service = _FakeDocumentsService(loadGate: loadGate);
    _registerControllers(service);

    await tester.pumpWidget(const _TestApp(home: DocumentsScreen()));
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('documents_initial_shimmer')), findsOneWidget);

    loadGate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('documents_initial_shimmer')), findsNothing);
    expect(find.text('no_provider_documents'), findsOneWidget);
  });

  testWidgets('documents screen renders empty state with retry', (WidgetTester tester) async {
    final _FakeDocumentsService service = _FakeDocumentsService();
    _registerControllers(service);

    await tester.pumpWidget(const _TestApp(home: DocumentsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('documents_empty_state')), findsOneWidget);
    expect(find.text('no_provider_documents'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('documents_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('documents_retry_button')));
    await tester.pumpAndSettle();
    expect(service.definitionsLoadCount, 2);
    expect(service.myDocumentsLoadCount, 2);
  });

  testWidgets('documents screen renders statuses and completes submit and re-upload flows', (
    WidgetTester tester,
  ) async {
    final _FakeDocumentsService service = _FakeDocumentsService(documents: _documentsFixture());
    _registerControllers(service);

    await tester.pumpWidget(const _TestApp(home: DocumentsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('document_card_doc-required')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('document_card_doc-pending')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('document_card_doc-approved')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('document_card_doc-rejected')), findsOneWidget);
    expect(find.text('required_document'), findsOneWidget);
    expect(find.text('optional_document'), findsNWidgets(3));
    expect(find.text('pending'), findsOneWidget);
    expect(find.text('approved'), findsOneWidget);
    expect(find.text('rejected'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('document_action_doc-required')));
    await tester.pumpAndSettle();

    expect(find.byType(DocumentUploadSheet), findsOneWidget);
    expect(find.byType(UploadPicker), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('upload_picker_provider_document_doc-required')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_add_provider_document_doc-required')));
    await tester.pumpAndSettle();
    expect(find.text('license.pdf'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('document_submit_doc-required')));
    await tester.pumpAndSettle();

    expect(service.submitRequests, hasLength(1));
    expect(service.submitRequests.single.documentId, 'doc-required');
    expect(service.submitRequests.single.fileUrl, 'https://cdn.example.com/provider-documents/license.pdf');
    expect(DocumentsController.find.documents.first.submission?.status, DocumentStatus.pending);
    expect(find.byType(DocumentUploadSheet), findsNothing);

    final Finder rejectedAction = find.byKey(const ValueKey<String>('document_action_doc-rejected'));
    await tester.scrollUntilVisible(rejectedAction, 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(rejectedAction);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_add_provider_document_doc-rejected')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('document_submit_doc-rejected')));
    await tester.pumpAndSettle();

    expect(service.updatedSubmissionIds, <String>['submission-rejected']);
    expect(find.byType(DocumentUploadSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _registerControllers(_FakeDocumentsService service) {
  Get.put<DocumentsController>(DocumentsController(documentsService: service));
  Get.put<UploadsController>(UploadsController(uploadsService: const _FakeUploadsService()));
}

List<DocumentModel> _documentsFixture() {
  return <DocumentModel>[
    const DocumentModel(id: 'doc-required', name: 'Business License', isRequired: true),
    const DocumentModel(
      id: 'doc-pending',
      name: 'Tax Certificate',
      isSubmitted: true,
      submission: DocumentSubmissionModel(
        id: 'submission-pending',
        documentId: 'doc-pending',
        fileUrl: 'provider-documents/tax.pdf',
        status: DocumentStatus.pending,
        rawStatus: 'PENDING',
      ),
    ),
    const DocumentModel(
      id: 'doc-approved',
      name: 'Identity Document',
      isSubmitted: true,
      submission: DocumentSubmissionModel(
        id: 'submission-approved',
        documentId: 'doc-approved',
        fileUrl: 'provider-documents/identity.pdf',
        status: DocumentStatus.approved,
        rawStatus: 'APPROVED',
      ),
    ),
    const DocumentModel(
      id: 'doc-rejected',
      name: 'Insurance Certificate',
      isSubmitted: true,
      submission: DocumentSubmissionModel(
        id: 'submission-rejected',
        documentId: 'doc-rejected',
        fileUrl: 'provider-documents/insurance.pdf',
        status: DocumentStatus.rejected,
        rawStatus: 'REJECTED',
      ),
    ),
  ];
}

class _TestApp extends StatelessWidget {
  final Widget home;

  const _TestApp({required this.home});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (BuildContext context, Widget? child) => GetMaterialApp(home: home),
    );
  }
}

class _FakeDocumentsService implements DocumentsService {
  final Completer<void>? loadGate;
  final List<DocumentModel> definitions;
  final List<DocumentModel> documents;
  final List<SubmitDocumentRequestModel> submitRequests = <SubmitDocumentRequestModel>[];
  final List<String> updatedSubmissionIds = <String>[];
  int definitionsLoadCount = 0;
  int myDocumentsLoadCount = 0;

  _FakeDocumentsService({
    this.loadGate,
    this.definitions = const <DocumentModel>[],
    this.documents = const <DocumentModel>[],
  });

  @override
  Future<List<DocumentModel>> getDocumentDefinitions() async {
    definitionsLoadCount++;
    await loadGate?.future;
    return definitions;
  }

  @override
  Future<List<DocumentModel>> getMyDocuments() async {
    myDocumentsLoadCount++;
    await loadGate?.future;
    return documents;
  }

  @override
  Future<DocumentSubmissionModel?> submitDocument(SubmitDocumentRequestModel request) async {
    submitRequests.add(request);
    return DocumentSubmissionModel(
      id: 'submission-${request.documentId}',
      documentId: request.documentId,
      fileUrl: request.fileUrl,
      status: DocumentStatus.pending,
      rawStatus: 'PENDING',
    );
  }

  @override
  Future<DocumentSubmissionModel?> updateDocument({required String id, required String fileUrl}) async {
    updatedSubmissionIds.add(id);
    final DocumentModel document = documents.firstWhere((DocumentModel item) => item.submission?.id == id);
    return DocumentSubmissionModel(
      id: id,
      documentId: document.id,
      fileUrl: fileUrl,
      status: DocumentStatus.pending,
      rawStatus: 'PENDING',
    );
  }
}

class _FakeUploadsService implements UploadsService {
  const _FakeUploadsService();

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    return const UploadResultModel(
      id: 'upload-document-1',
      publicUrl: 'https://cdn.example.com/provider-documents/license.pdf',
    );
  }
}
