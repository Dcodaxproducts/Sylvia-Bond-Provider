import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/core/widgets/app_image.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/items/presentation/view/items_screen.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_inventory_view.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/inventory/items_search_bar.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';

import '../../fixtures/provider_sample_data.dart';

late _ItemsScreenService _itemsService;

void main() {
  setUp(() {
    _itemsService = _ItemsScreenService();
    Get.lazyPut<ItemsService>(() => _itemsService);
    Get.lazyPut<ItemsController>(() => ItemsController(itemsService: Get.find()));
    Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: const _UploadsScreenService()));
  });
  tearDown(Get.reset);

  test('items feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/items/data/repository/items_repo.dart',
      'lib/features/items/data/repository/items_repo_impl.dart',
      'lib/features/items/domain/service/items_service.dart',
      'lib/features/items/domain/service/items_service_impl.dart',
      'lib/features/items/domain/binding/items_binding.dart',
      'lib/features/items/presentation/controller/items_controller.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String bindingSource = File(
      'lib/features/items/domain/binding/items_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/items/presentation/controller/items_controller.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<ItemsRepo>'));
    expect(bindingSource, contains('Get.lazyPut<ItemsService>'));
    expect(bindingSource, contains('ItemsController(itemsService: Get.find())'));
    expect(controllerSource, contains('final ItemsService itemsService'));
  });

  test('items add item flow uses a separate route screen and app wrappers', () {
    final File addItemScreenFile = File('lib/features/items/presentation/view/add_item_screen.dart');
    final File editItemScreenFile = File('lib/features/items/presentation/view/edit_item_screen.dart');
    final File oldFormViewFile = File('lib/features/items/presentation/widgets/form/add_item_form_view.dart');
    final File categoryPickerFile = File(
      'lib/features/items/presentation/widgets/form/item_category_picker.dart',
    );

    expect(addItemScreenFile.existsSync(), isTrue);
    expect(editItemScreenFile.existsSync(), isTrue);
    expect(categoryPickerFile.existsSync(), isTrue);
    expect(oldFormViewFile.existsSync(), isFalse);

    final String itemsScreenSource = File(
      'lib/features/items/presentation/view/items_screen.dart',
    ).readAsStringSync();
    final String addItemScreenSource = addItemScreenFile.readAsStringSync();
    final String itemMediaUploadSource = File(
      'lib/features/items/presentation/widgets/form/item_media_upload.dart',
    ).readAsStringSync();
    final String cardSource = File(
      'lib/features/items/presentation/widgets/inventory/inventory_item_card.dart',
    ).readAsStringSync();

    expect(itemsScreenSource, contains('AppNav.push(const AddItemScreen())'));
    expect(itemsScreenSource, isNot(contains('AddItemFormView')));
    expect(itemsScreenSource, isNot(contains('isAddingItem')));
    expect(itemsScreenSource, isNot(contains('showAddItem')));
    expect(addItemScreenSource, contains('class AddItemScreen'));
    expect(addItemScreenSource, contains('CreateItemRequestModel'));
    expect(addItemScreenSource, contains('ItemCategoryPicker'));
    expect(addItemScreenSource, isNot(contains('stock_limit_field')));
    expect(addItemScreenSource, isNot(contains('_stockController')));
    expect(itemMediaUploadSource, contains('UploadPicker('));
    expect(itemMediaUploadSource, contains('UploadFolder.providerItemImages'));
    expect(cardSource, contains('EditItemScreen(itemId: item.id)'));
    expect(addItemScreenSource, contains('PrimaryButton('));
    expect(addItemScreenSource, isNot(contains('ElevatedButton(')));
  });

  test('items controller does not own widget form primitives', () {
    final String source = File(
      'lib/features/items/presentation/controller/items_controller.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('TextEditingController')));
    expect(source, isNot(contains('GlobalKey<FormState>')));
    expect(source, isNot(contains('FocusManager')));
  });

  test('items form and inventory cards use shared app wrappers', () {
    final String formFieldSource = File(
      'lib/features/items/presentation/widgets/form/item_form_field.dart',
    ).readAsStringSync();
    final String modelSource = File(
      'lib/features/items/data/model/inventory_item_model.dart',
    ).readAsStringSync();
    final String cardSource = File(
      'lib/features/items/presentation/widgets/inventory/inventory_item_card.dart',
    ).readAsStringSync();

    expect(formFieldSource, contains('CustomTextField('));
    expect(formFieldSource, isNot(contains('TextFormField(')));
    expect(modelSource, contains('final String imageAsset;'));
    expect(modelSource, isNot(contains('final IconData icon;')));
    expect(cardSource, contains('AppImage('));
    expect(cardSource, isNot(contains('Icon(item.icon')));
  });

  test('items feature keeps UI state in the GetX controller', () async {
    final ItemsController controller = ItemsController.find;
    await controller.loadItems();

    const ItemsScreen screen = ItemsScreen();
    const ItemsInventoryView inventoryView = ItemsInventoryView();
    const ItemsSearchBar searchBar = ItemsSearchBar();
    const ItemsFilterTabs filterTabs = ItemsFilterTabs();

    expect(screen, isA<ItemsScreen>());
    expect(inventoryView, isA<ItemsInventoryView>());
    expect(searchBar, isA<ItemsSearchBar>());
    expect(filterTabs, isA<ItemsFilterTabs>());
    expect(controller.filteredItems.length, ItemsData.items.length);

    controller.updateSearchQuery('runner');
    expect(controller.filteredItems.map((InventoryItemModel item) => item.titleKey), <String>[
      'velocity_runners',
    ]);

    controller.updateSearchQuery('');
    controller.selectFilter('out_of_stock');
    expect(controller.filteredItems.map((InventoryItemModel item) => item.titleKey), <String>[
      'slate_minimalist_watch',
    ]);
  });

  testWidgets('items screen shows inventory list and opens add item form', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: ItemsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    final Scaffold inventoryScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(inventoryScaffold.floatingActionButton, isNotNull);
    expect(inventoryScaffold.floatingActionButton, isA<Padding>());
    final Padding fabPadding = inventoryScaffold.floatingActionButton! as Padding;
    expect(fabPadding.padding, isA<EdgeInsets>());
    expect((fabPadding.padding as EdgeInsets).bottom, greaterThanOrEqualTo(90.sp));
    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsOneWidget);
    expect(find.text('inventory'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('items_search_field')), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('search_items_hint'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(ItemsData.filters.length));
    expect(find.text('all_items'), findsOneWidget);
    expect(find.text('in_stock'), findsOneWidget);
    expect(find.text('active'), findsWidgets);
    expect(find.text('out_of_stock'), findsWidgets);
    expect(find.text('premium_cotton_tee'), findsOneWidget);
    expect(find.byType(AppImage), findsWidgets);
    expect(ItemsData.items.length, 5);

    await tester.enterText(find.byKey(const ValueKey<String>('items_search_field')), 'runner');
    await tester.pumpAndSettle();
    expect(find.text('velocity_runners'), findsOneWidget);
    expect(find.text('premium_cotton_tee'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey<String>('items_search_field')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('items_filter_out_of_stock')));
    await tester.pumpAndSettle();
    expect(find.text('slate_minimalist_watch'), findsOneWidget);
    expect(find.text('premium_cotton_tee'), findsNothing);

    await tester.tap(find.text('all_items'));
    await tester.pumpAndSettle();
    final Finder premiumCard = find.byKey(const ValueKey<String>('item_card_premium_cotton_tee'));
    expect(find.descendant(of: premiumCard, matching: find.text('active')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('item_switch_premium_cotton_tee')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: premiumCard, matching: find.text('inactive')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('studio_headphones'),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('studio_headphones'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('items_add_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsNothing);
    expect(find.byKey(const ValueKey<String>('add_item_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('items_form_view')), findsOneWidget);
    expect(find.text('add_new_item'), findsOneWidget);
    expect(find.text('basic_info'), findsOneWidget);
    expect(find.text('item_name'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('item_name_field')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey<String>('item_name_field')), 'Wireless Headphones');
    await tester.pumpAndSettle();
    expect(find.text('Wireless Headphones'), findsOneWidget);

    final Finder formScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('media_upload'), 280, scrollable: formScroll);
    expect(find.text('media_upload'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('price_dollar_field')),
      280,
      scrollable: formScroll,
    );
    expect(find.text('pricing_inventory'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('price_dollar_field')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('stock_limit_field')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('upload_picker_items_media')),
      -280,
      scrollable: formScroll,
    );
    expect(find.byKey(const ValueKey<String>('upload_picker_items_media')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('item_category_field')),
      420,
      scrollable: formScroll,
    );
    expect(find.byKey(const ValueKey<String>('item_category_field')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('item_form_availability_switch')),
      520,
      scrollable: formScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('item_form_availability_switch')));
    await tester.pumpAndSettle();
    expect(find.text('availability'), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);
    Switch availabilitySwitch = tester.widget<Switch>(
      find.byKey(const ValueKey<String>('item_form_availability_switch')),
    );
    expect(availabilitySwitch.value, isTrue);
    await tester.tap(find.byKey(const ValueKey<String>('item_form_availability_switch')));
    await tester.pumpAndSettle();
    availabilitySwitch = tester.widget<Switch>(
      find.byKey(const ValueKey<String>('item_form_availability_switch')),
    );
    expect(availabilitySwitch.value, isFalse);
    await tester.scrollUntilVisible(find.text('save_changes'), 280, scrollable: formScroll);
    expect(find.text('save_changes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('items_form_back_button')),
      -600,
      scrollable: formScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('items_form_back_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('items_form_back_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('add_item_screen')), findsNothing);
    expect(find.byKey(const ValueKey<String>('items_form_view')), findsNothing);
  });

  testWidgets('valid add item save returns to the inventory route', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: ItemsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('items_add_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('add_item_screen')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey<String>('item_name_field')), 'Wireless Headphones');
    final Finder formScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('price_dollar_field')),
      280,
      scrollable: formScroll,
    );
    await tester.enterText(find.byKey(const ValueKey<String>('price_dollar_field')), '120');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('item_category_field')),
      320,
      scrollable: formScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('item_category_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfumes').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(PrimaryButton), 280, scrollable: formScroll);
    final PrimaryButton saveButton = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(saveButton.onPressed, isNotNull);
    saveButton.onPressed!();
    await tester.pumpAndSettle();

    expect(_itemsService.createdRequests.single.name, 'Wireless Headphones');
    expect(_itemsService.createdRequests.single.price, 120);
    expect(_itemsService.createdRequests.single.categoryId, 'cat-1');
    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('add_item_screen')), findsNothing);
  });

  testWidgets('inventory item tap opens edit item route and update submits through controller', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: ItemsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('item_card_premium_cotton_tee')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('edit_item_screen')), findsOneWidget);
    expect(find.text('edit_item'), findsOneWidget);
    expect(find.text('premium_cotton_tee'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('item_name_field')),
      'Premium Cotton Tee Updated',
    );
    final Finder formScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.byType(PrimaryButton), 320, scrollable: formScroll);
    tester.widget<PrimaryButton>(find.byType(PrimaryButton).first).onPressed!();
    await tester.pumpAndSettle();

    expect(_itemsService.updatedRequests.single.name, 'Premium Cotton Tee Updated');
    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('edit_item_screen')), findsNothing);
  });

  testWidgets('edit item shows shimmer while item detail is loading', (WidgetTester tester) async {
    _itemsService.detailGate = Completer<void>();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: ItemsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('item_card_premium_cotton_tee')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));

    expect(find.byKey(const ValueKey<String>('edit_item_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('edit_item_shimmer')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('item_name_field')), findsNothing);

    _itemsService.detailGate!.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('edit_item_shimmer')), findsNothing);
    expect(find.byKey(const ValueKey<String>('item_name_field')), findsOneWidget);
  });
}

class _ItemsScreenService implements ItemsService {
  final List<CreateItemRequestModel> createdRequests = <CreateItemRequestModel>[];
  final List<UpdateItemRequestModel> updatedRequests = <UpdateItemRequestModel>[];
  Completer<void>? detailGate;

  @override
  Future<InventoryListModel> getItems({InventoryQueryModel query = const InventoryQueryModel()}) async {
    return InventoryListModel.fromItems(ItemsData.items);
  }

  @override
  Future<InventoryStatsModel> getStats() async {
    return InventoryStatsModel(totalItems: ItemsData.items.length, activeItems: 4, inactiveItems: 1);
  }

  @override
  Future<List<ItemCategoryModel>> getGiftCategories() async {
    return const <ItemCategoryModel>[ItemCategoryModel(id: 'cat-1', name: 'Perfumes')];
  }

  @override
  Future<List<InventoryItemModel>> getLookupItems() async => List<InventoryItemModel>.from(ItemsData.items);

  @override
  Future<InventoryItemModel?> createItem(CreateItemRequestModel request) async {
    createdRequests.add(request);
    return ItemsData.items.first.copyWith(
      id: 'gift-created',
      titleKey: request.name,
      price: '\$${request.price.toStringAsFixed(2)}',
      stockKey: 'Perfumes',
      categoryId: request.categoryId,
      categoryName: 'Perfumes',
    );
  }

  @override
  Future<InventoryItemModel?> getItemDetails(String id) async {
    await detailGate?.future;
    final InventoryItemModel? item = ItemsData.items.firstWhereOrNull(
      (InventoryItemModel item) => item.id == id,
    );
    return item?.copyWith(name: item.titleKey, priceValue: 24, categoryId: 'cat-1', categoryName: 'Perfumes');
  }

  @override
  Future<InventoryItemModel?> updateItem({
    required String id,
    required UpdateItemRequestModel request,
  }) async {
    updatedRequests.add(request);
    return ItemsData.items.first.copyWith(
      id: id,
      titleKey: request.name ?? 'Premium Cotton Tee',
      price: request.price == null ? '\$24.00' : '\$${request.price!.toStringAsFixed(2)}',
    );
  }

  @override
  Future<InventoryItemModel?> updateAvailability({required String id, required bool isActive}) async {
    return ItemsData.items
        .firstWhere((InventoryItemModel item) => item.id == id)
        .copyWith(availability: isActive ? ItemAvailability.active : ItemAvailability.inactive);
  }

  @override
  Future<bool> deleteItem(String id) async => true;
}

class _UploadsScreenService implements UploadsService {
  const _UploadsScreenService();

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    return UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/${file.fileName}');
  }
}
