import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_picker_item_status.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('uploads picker keeps focused architecture files', () {
    final List<String> expectedFiles = <String>[
      'lib/features/uploads/data/enum/upload_picker_item_status.dart',
      'lib/features/uploads/data/model/upload_picker_item_model.dart',
      'lib/features/uploads/presentation/widgets/upload_picker.dart',
      'lib/features/uploads/presentation/widgets/upload_picker_add_button.dart',
      'lib/features/uploads/presentation/widgets/upload_picker_preview.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String controllerSource = File(
      'lib/features/uploads/presentation/controller/uploads_controller.dart',
    ).readAsStringSync();
    final String pickerSource = File(
      'lib/features/uploads/presentation/widgets/upload_picker.dart',
    ).readAsStringSync();
    final String previewSource = File(
      'lib/features/uploads/presentation/widgets/upload_picker_preview.dart',
    ).readAsStringSync();

    expect(controllerSource, isNot(contains('ImagePicker')));
    expect(controllerSource, isNot(contains('XFile')));
    expect(controllerSource, isNot(contains('FilePicker')));
    expect(controllerSource, isNot(contains('PlatformFile')));
    expect(pickerSource, contains('ImagePicker'));
    expect(pickerSource, contains('FilePicker'));
    expect(pickerSource, contains('GetBuilder<UploadsController>'));
    expect(pickerSource, contains('ValueNotifier'));
    expect(previewSource, contains('item.isImage'));
    expect(previewSource, contains('Iconsax.document_text'));
  });

  test('controller manages selected upload items and emitted urls', () async {
    final _FakeUploadsService service = _FakeUploadsService(
      results: <String, UploadResultModel?>{
        'front.png': const UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/front.png'),
        'broken.png': null,
      },
    );
    final UploadsController controller = UploadsController(uploadsService: service);

    expect(controller.itemsFor('items_media'), isEmpty);
    expect(controller.canAddFiles(pickerId: 'items_media', maxFiles: 1), isTrue);

    await controller.addPickedFile(
      pickerId: 'items_media',
      maxFiles: 1,
      file: const UploadFileModel(
        folder: UploadFolder.providerItemImages,
        fileName: 'front.png',
        contentType: 'image/png',
        bytes: <int>[1, 2, 3],
      ),
    );

    expect(controller.itemsFor('items_media'), hasLength(1));
    expect(controller.itemsFor('items_media').single.status, UploadPickerItemStatus.uploaded);
    expect(controller.uploadedUrlsFor('items_media'), <String>['https://cdn.example.com/front.png']);
    expect(controller.canAddFiles(pickerId: 'items_media', maxFiles: 1), isFalse);

    await controller.addPickedFile(
      pickerId: 'items_media',
      maxFiles: 1,
      file: const UploadFileModel(
        folder: UploadFolder.providerItemImages,
        fileName: 'ignored.png',
        contentType: 'image/png',
        bytes: <int>[4],
      ),
    );
    expect(service.uploadedFileNames, isNot(contains('ignored.png')));
    expect(controller.itemsFor('items_media'), hasLength(1));

    controller.removePickedFile(
      pickerId: 'items_media',
      itemId: controller.itemsFor('items_media').single.id,
    );
    expect(controller.itemsFor('items_media'), isEmpty);

    await controller.addPickedFile(
      pickerId: 'items_media',
      maxFiles: 2,
      file: const UploadFileModel(
        folder: UploadFolder.providerItemImages,
        fileName: 'broken.png',
        contentType: 'image/png',
        bytes: <int>[5],
      ),
    );
    expect(controller.itemsFor('items_media').single.status, UploadPickerItemStatus.failed);
    expect(controller.itemsFor('items_media').single.errorKey, 'media_upload_failed');
    expect(controller.uploadedUrlsFor('items_media'), isEmpty);
  });

  testWidgets('upload picker renders add, preview, remove, error, and url callback', (
    WidgetTester tester,
  ) async {
    final _FakeUploadsService service = _FakeUploadsService(
      results: <String, UploadResultModel?>{
        'item.png': const UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/item.png'),
        'failed.png': null,
      },
    );
    final List<List<String>> emittedUrls = <List<String>>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: service));
            }),
            home: Scaffold(
              body: UploadPicker(
                pickerId: 'items_media',
                folder: UploadFolder.providerItemImages,
                titleKey: 'item_media',
                maxFiles: 2,
                onChanged: emittedUrls.add,
                pickFile: () async => const UploadFileModel(
                  folder: UploadFolder.providerItemImages,
                  fileName: 'item.png',
                  contentType: 'image/png',
                  bytes: <int>[1, 2, 3],
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('upload_picker_items_media')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('upload_picker_add_items_media')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_add_items_media')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('upload_picker_item_items_media-0-item.png')), findsOneWidget);
    expect(find.text('item.png'), findsOneWidget);
    expect(emittedUrls.single, <String>['https://cdn.example.com/item.png']);

    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_remove_items_media-0-item.png')));
    await tester.pumpAndSettle();

    expect(find.text('item.png'), findsNothing);
    expect(emittedUrls.last, isEmpty);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              if (!Get.isRegistered<UploadsController>()) {
                Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: service));
              }
            }),
            home: Scaffold(
              body: UploadPicker(
                pickerId: 'items_media_error',
                folder: UploadFolder.providerItemImages,
                titleKey: 'item_media',
                maxFiles: 1,
                onChanged: emittedUrls.add,
                pickFile: () async => const UploadFileModel(
                  folder: UploadFolder.providerItemImages,
                  fileName: 'failed.png',
                  contentType: 'image/png',
                  bytes: <int>[4],
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_add_items_media_error')));
    await tester.pumpAndSettle();

    expect(find.text('media_upload_failed'), findsOneWidget);
    expect(emittedUrls.last, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('upload picker keeps full available width when there is no media', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              Get.lazyPut<UploadsController>(
                () => UploadsController(
                  uploadsService: _FakeUploadsService(results: const <String, UploadResultModel?>{}),
                ),
              );
            }),
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: UploadPicker(
                  pickerId: 'items_media_empty',
                  folder: UploadFolder.providerItemImages,
                  titleKey: 'item_media',
                  maxFiles: 5,
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pump();

    final double pickerWidth = tester
        .getSize(find.byKey(const ValueKey<String>('upload_picker_items_media_empty')))
        .width;
    final double scaffoldWidth = tester.getSize(find.byType(Scaffold)).width;

    expect(pickerWidth, scaffoldWidth - 48);
  });

  testWidgets('document upload picker renders file metadata and document preview', (
    WidgetTester tester,
  ) async {
    final _FakeUploadsService service = _FakeUploadsService(
      results: <String, UploadResultModel?>{
        'license.pdf': const UploadResultModel(
          id: 'upload-document-1',
          publicUrl: 'https://cdn.example.com/provider-documents/license.pdf',
        ),
      },
    );
    final List<List<String>> emittedUrls = <List<String>>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: service));
            }),
            home: Scaffold(
              body: UploadPicker(
                pickerId: 'provider_documents',
                folder: UploadFolder.providerDocuments,
                titleKey: 'provider_documents',
                maxFiles: 1,
                onChanged: emittedUrls.add,
                pickFile: () async => const UploadFileModel(
                  folder: UploadFolder.providerDocuments,
                  fileName: 'license.pdf',
                  contentType: 'application/pdf',
                  bytes: <int>[37, 80, 68, 70],
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pump();

    expect(find.text('add_document'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('upload_picker_add_provider_documents')));
    await tester.pumpAndSettle();

    expect(find.text('license.pdf'), findsOneWidget);
    expect(find.text('application/pdf'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('upload_picker_document_icon_provider_documents-0-license.pdf')),
      findsOneWidget,
    );
    expect(emittedUrls.single, <String>['https://cdn.example.com/provider-documents/license.pdf']);
    expect(tester.takeException(), isNull);
  });
}

class _FakeUploadsService implements UploadsService {
  final Map<String, UploadResultModel?> results;
  final List<String> uploadedFileNames = <String>[];

  _FakeUploadsService({required this.results});

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    uploadedFileNames.add(file.fileName);
    await Future<void>.delayed(Duration.zero);
    return results[file.fileName];
  }
}
