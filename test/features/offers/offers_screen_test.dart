import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/core/widgets/app_image.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart' as item_models;
import 'package:sylvia_bond_provider/features/items/domain/service/items_service.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/domain/service/offers_service.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/view/offers_screen.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _OffersScreenService offersService;
  late _ItemsLookupService itemsService;

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    offersService = _OffersScreenService();
    itemsService = _ItemsLookupService();
    Get.lazyPut<ItemsService>(() => itemsService);
    Get.lazyPut<ItemsController>(() => ItemsController(itemsService: Get.find()));
    Get.lazyPut<OffersService>(() => offersService);
    Get.lazyPut<OffersController>(() => OffersController(offersService: Get.find()));
  });
  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.reset();
  });

  test('offers feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/offers/data/enum/offer_status.dart',
      'lib/features/offers/data/model/models.dart',
      'lib/features/offers/data/model/offer_model.dart',
      'lib/features/offers/data/repository/offers_repo.dart',
      'lib/features/offers/data/repository/offers_repo_impl.dart',
      'lib/features/offers/domain/service/offers_service.dart',
      'lib/features/offers/domain/service/offers_service_impl.dart',
      'lib/features/offers/domain/binding/offers_binding.dart',
      'lib/features/offers/presentation/controller/offers_controller.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }
    expect(Directory('lib/features/offers/data/model/dummy').existsSync(), isFalse);

    final String bindingSource = File(
      'lib/features/offers/domain/binding/offers_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/offers/presentation/controller/offers_controller.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<OffersRepo>'));
    expect(bindingSource, contains('Get.lazyPut<OffersService>'));
    expect(bindingSource, contains('OffersController(offersService: Get.find())'));
    expect(controllerSource, contains('final OffersService offersService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
  });

  test('offers flow uses a separate create route and shared app wrappers', () {
    final File createOfferScreenFile = File('lib/features/offers/presentation/view/create_offer_screen.dart');
    final File editOfferScreenFile = File('lib/features/offers/presentation/view/edit_offer_screen.dart');
    final String offersScreenSource = File(
      'lib/features/offers/presentation/view/offers_screen.dart',
    ).readAsStringSync();
    final String createOfferScreenSource = createOfferScreenFile.readAsStringSync();
    final String offerDetailSource = File(
      'lib/features/offers/presentation/view/offer_detail_screen.dart',
    ).readAsStringSync();
    final String itemPickerSource = File(
      'lib/features/offers/presentation/widgets/form/offer_item_picker.dart',
    ).readAsStringSync();
    final String dateFieldsSource = File(
      'lib/features/offers/presentation/widgets/form/offer_date_fields.dart',
    ).readAsStringSync();

    expect(createOfferScreenFile.existsSync(), isTrue);
    expect(editOfferScreenFile.existsSync(), isTrue);
    expect(offersScreenSource, contains('AppNav.push(const CreateOfferScreen())'));
    expect(offerDetailSource, contains('AppNav.push(EditOfferScreen(offerId: offer.id))'));
    expect(createOfferScreenSource, contains('appBar: const AppRouteAppBar('));
    expect(createOfferScreenSource, isNot(contains('AppRouteHeader(')));
    expect(createOfferScreenSource, isNot(contains('ItemsHeader(')));
    expect(createOfferScreenSource, contains('OfferItemPicker('));
    expect(createOfferScreenSource, contains('PrimaryButton('));
    expect(createOfferScreenSource, contains('CustomTextField('));
    expect(createOfferScreenSource, contains('offer_title_field'));
    expect(dateFieldsSource, contains('start_date_field'));
    expect(itemPickerSource, contains('GetBuilder<ItemsController>'));
    expect(itemPickerSource, contains('AppImage('));
    expect(createOfferScreenSource, isNot(contains('ElevatedButton(')));
    expect(createOfferScreenSource, isNot(contains('TextFormField(')));
  });

  test('offers controller groups loaded offers by status', () async {
    final OffersController controller = OffersController.find;
    await controller.loadOffers();

    expect(controller.activeOffers.length, 2);
    expect(controller.scheduledOffers.length, 2);
    expect(controller.activeOffers.map((OfferModel offer) => offer.titleKey), <String>[
      'summer_flash_sale',
      'first_time_buyer_perk',
    ]);
    expect(controller.scheduledOffers.map((OfferModel offer) => offer.titleKey), <String>[
      'back_to_school_promo',
      'labor_day_weekend',
    ]);
  });

  testWidgets('offers screen shows promotions and opens create offer form', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('offers_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offers_list_view')), findsOneWidget);
    expect(find.text('promotional_offers'), findsOneWidget);
    expect(find.byType(AppImage), findsWidgets);
    expect(find.byKey(const ValueKey<String>('create_offer_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('offers_create_fab')), findsOneWidget);
    expect(find.text('active_promotions'), findsOneWidget);
    expect(find.text('summer_flash_sale'), findsOneWidget);
    expect(find.text('first_time_buyer_perk'), findsOneWidget);

    final FloatingActionButton createFab = tester.widget<FloatingActionButton>(
      find.byKey(const ValueKey<String>('offers_create_fab')),
    );
    createFab.onPressed!();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('create_offer_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offers_create_form')), findsOneWidget);
    expect(find.text('create_offer'), findsOneWidget);
    expect(find.text('item_selection'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offer_item_picker')), findsOneWidget);
    expect(find.text('Luxury Perfume'), findsOneWidget);
    expect(find.text('discount_details'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(find.byKey(const ValueKey<String>('offer_title_field')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offer_value_field')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('offer_item_option_gift-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey<String>('offer_title_field')), 'Weekend Discount');
    await tester.enterText(find.byKey(const ValueKey<String>('offer_value_field')), '20');
    final Finder formScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('start_date_field')),
      260,
      scrollable: formScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('start_date_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('start_date_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('activate_offer_switch')),
      320,
      scrollable: formScroll,
    );
    Switch activateSwitch = tester.widget<Switch>(
      find.byKey(const ValueKey<String>('activate_offer_switch')),
    );
    expect(activateSwitch.value, isTrue);
    activateSwitch.onChanged!(false);
    await tester.pumpAndSettle();
    activateSwitch = tester.widget<Switch>(find.byKey(const ValueKey<String>('activate_offer_switch')));
    expect(activateSwitch.value, isFalse);

    await tester.scrollUntilVisible(find.byType(PrimaryButton), 320, scrollable: formScroll);
    final PrimaryButton publishButton = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(publishButton.onPressed, isNotNull);
    publishButton.onPressed!();
    await tester.pumpAndSettle();

    expect(offersService.createdRequests, hasLength(1));
    expect(offersService.createdRequests.single.itemId, 'gift-1');
    expect(offersService.createdRequests.single.title, 'Weekend Discount');
    expect(offersService.createdRequests.single.discountValue, 20);
    expect(offersService.createdRequests.single.startDate, isNotNull);
    expect(offersService.createdRequests.single.isActive, isFalse);
    expect(find.byKey(const ValueKey<String>('offers_list_view')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('create_offer_screen')), findsNothing);
    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('back_to_school_promo'), 320, scrollable: listScroll);
    expect(find.text('scheduled'), findsWidgets);
    expect(find.text('back_to_school_promo'), findsOneWidget);
  });

  testWidgets('offers screen shows empty state with create action when no offers exist', (
    WidgetTester tester,
  ) async {
    offersService.offers = const <OfferModel>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('offers_empty_state')), findsOneWidget);
    expect(find.text('no_offers_found'), findsOneWidget);
    expect(find.text('no_offers_found_subtitle'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('create_offer_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offers_create_fab')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('create_offer_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('create_offer_screen')), findsOneWidget);
  });

  testWidgets('offers screen shows pending backend offers', (WidgetTester tester) async {
    offersService.offers = <OfferModel>[
      OfferModel.fromJson(<String, dynamic>{
        'id': 'pending-offer-1',
        'title': 'QA Gift Hamper Summer Boost',
        'description': 'Limited summer promotion for curated gift hamper orders.',
        'discountType': 'PERCENTAGE',
        'discountValue': 20,
        'status': 'PENDING',
        'isActive': true,
        'startDate': '2026-07-03T00:00:00.000Z',
        'endDate': '2026-07-31T23:59:59.000Z',
        'item': <String, dynamic>{
          'id': 'gift-1',
          'name': 'QA API Gift Hamper 20260630172421',
          'imageUrls': <String>[],
        },
      }),
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pump();

    expect(find.text('pending'), findsWidgets);
    expect(find.text('QA Gift Hamper Summer Boost'), findsOneWidget);
  });

  testWidgets('offers filter tabs switch between all and status-specific offers', (
    WidgetTester tester,
  ) async {
    offersService.offers = <OfferModel>[
      OfferModel.fromJson(<String, dynamic>{
        'id': 'active-offer-1',
        'title': 'Active Weekend Deal',
        'description': 'Active offer.',
        'discountType': 'PERCENTAGE',
        'discountValue': 10,
        'status': 'ACTIVE',
        'isActive': true,
        'startDate': '2026-07-01T00:00:00.000Z',
        'endDate': '2026-07-20T23:59:59.000Z',
        'item': <String, dynamic>{'id': 'gift-1', 'name': 'Flower', 'imageUrls': <String>[]},
      }),
      OfferModel.fromJson(<String, dynamic>{
        'id': 'pending-offer-1',
        'title': 'Pending Hamper Deal',
        'description': 'Pending offer.',
        'discountType': 'FIXED_AMOUNT',
        'discountValue': 12,
        'status': 'PENDING',
        'isActive': true,
        'startDate': '2026-07-03T00:00:00.000Z',
        'endDate': '2026-07-31T23:59:59.000Z',
        'item': <String, dynamic>{'id': 'gift-2', 'name': 'Hamper', 'imageUrls': <String>[]},
      }),
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('offers_filter_all')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offers_filter_active')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offers_filter_pending')), findsOneWidget);
    expect(find.text('Active Weekend Deal'), findsOneWidget);
    expect(find.text('Pending Hamper Deal'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('offers_filter_active')));
    await tester.pumpAndSettle();

    expect(find.text('Active Weekend Deal'), findsOneWidget);
    expect(find.text('Pending Hamper Deal'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('offers_filter_pending')));
    await tester.pumpAndSettle();

    expect(find.text('Active Weekend Deal'), findsNothing);
    expect(find.text('Pending Hamper Deal'), findsOneWidget);
  });

  testWidgets('offer card opens detail route and delete action removes the offer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('offer_card_summer_flash_sale')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('offer_detail_screen')), findsOneWidget);
    expect(find.text('Weekend Discount'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('offer_delete_button')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey<String>('offer_delete_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('offer_delete_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();

    expect(offersService.deletedIds, <String>['summer_flash_sale']);
    expect(find.byKey(const ValueKey<String>('offer_detail_screen')), findsNothing);
    expect(find.byKey(const ValueKey<String>('offers_list_view')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('offer_card_summer_flash_sale')), findsNothing);
  });

  testWidgets('offer detail opens edit form and update submits edited offer', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: OffersScreen());
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('offer_card_summer_flash_sale')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('offer_detail_screen')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('offer_edit_button')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey<String>('offer_edit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('edit_offer_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('edit_offer_form_view')), findsOneWidget);
    expect(find.text('edit_offer'), findsOneWidget);
    expect(find.text('Luxury Perfume'), findsOneWidget);
    expect(find.text('Weekend Discount'), findsWidgets);
    expect(find.text('20'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey<String>('offer_title_field')), 'Updated Weekend Deal');
    await tester.enterText(find.byKey(const ValueKey<String>('offer_value_field')), '25');
    final Finder formScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('save_changes'), 320, scrollable: formScroll);
    final PrimaryButton saveButton = tester.widget<PrimaryButton>(find.byType(PrimaryButton).last);
    expect(saveButton.onPressed, isNotNull);
    saveButton.onPressed!();
    await tester.pumpAndSettle();

    expect(offersService.updatedIds, <String>['summer_flash_sale']);
    expect(offersService.updatedRequests.single.itemId, 'gift-1');
    expect(offersService.updatedRequests.single.title, 'Updated Weekend Deal');
    expect(offersService.updatedRequests.single.discountValue, 25);
    expect(offersService.updatedRequests.single.startDate, isNotNull);
    expect(offersService.updatedRequests.single.isActive, isTrue);
    expect(find.byKey(const ValueKey<String>('edit_offer_screen')), findsNothing);
    expect(find.byKey(const ValueKey<String>('offer_detail_screen')), findsOneWidget);
  });
}

class _OffersScreenService implements OffersService {
  List<OfferModel> offers = OffersData.offers;
  final List<OfferRequestModel> createdRequests = <OfferRequestModel>[];
  final List<OfferRequestModel> updatedRequests = <OfferRequestModel>[];
  final List<String> updatedIds = <String>[];
  final List<String> deletedIds = <String>[];

  @override
  Future<OfferListModel> getOffers({OfferQueryModel query = const OfferQueryModel()}) async {
    return OfferListModel.fromItems(offers);
  }

  @override
  Future<OfferModel?> getOfferDetails(String id) async {
    if (id == 'summer_flash_sale') {
      return OfferModel.fromJson(<String, dynamic>{
        'id': id,
        'title': 'Weekend Discount',
        'description': 'Weekend-only campaign.',
        'discountType': 'PERCENTAGE',
        'discountValue': 20,
        'status': 'ACTIVE',
        'isActive': true,
        'startDate': '2026-06-01T00:00:00.000Z',
        'endDate': '2026-06-03T23:59:59.000Z',
        'eligibilityRules': 'First-time customers only.',
        'item': <String, dynamic>{'id': 'gift-1', 'name': 'Luxury Perfume', 'imageUrls': <String>[]},
      });
    }
    return OffersData.offers.firstWhere((OfferModel offer) => offer.id == id);
  }

  @override
  Future<OfferModel?> createOffer({required OfferRequestModel request}) async {
    createdRequests.add(request);
    return OffersData.offers.first.copyWith(id: 'created_offer', titleKey: request.title ?? 'created_offer');
  }

  @override
  Future<OfferModel?> updateOffer({required String id, required OfferRequestModel request}) async {
    updatedIds.add(id);
    updatedRequests.add(request);
    return OfferModel.fromJson(<String, dynamic>{
      'id': id,
      'title': request.title ?? 'Weekend Discount',
      'description': request.description ?? 'Weekend-only campaign.',
      'discountType': request.discountType?.apiValue ?? 'PERCENTAGE',
      'discountValue': request.discountValue ?? 20,
      'status': request.status?.apiValue ?? OfferStatus.active.apiValue,
      'isActive': request.isActive ?? true,
      'startDate': request.startDate ?? '2026-06-01T00:00:00.000Z',
      'endDate': request.endDate,
      'eligibilityRules': request.eligibilityRules,
      'item': <String, dynamic>{
        'id': request.itemId ?? 'gift-1',
        'name': 'Luxury Perfume',
        'imageUrls': <String>[],
      },
    });
  }

  @override
  Future<bool> deleteOffer(String id) async {
    deletedIds.add(id);
    return true;
  }
}

class _ItemsLookupService implements ItemsService {
  @override
  Future<item_models.InventoryListModel> getItems({
    item_models.InventoryQueryModel query = const item_models.InventoryQueryModel(),
  }) async {
    return item_models.InventoryListModel(
      items: ItemsData.items,
      page: 1,
      limit: ItemsData.items.length,
      total: ItemsData.items.length,
      totalPages: 1,
    );
  }

  @override
  Future<item_models.InventoryStatsModel> getStats() async {
    return const item_models.InventoryStatsModel(totalItems: 1, activeItems: 1, inactiveItems: 0);
  }

  @override
  Future<List<item_models.ItemCategoryModel>> getGiftCategories() async {
    return const <item_models.ItemCategoryModel>[];
  }

  @override
  Future<List<item_models.InventoryItemModel>> getLookupItems() async {
    return const <item_models.InventoryItemModel>[
      item_models.InventoryItemModel(
        id: 'gift-1',
        titleKey: 'Luxury Perfume',
        name: 'Luxury Perfume',
        price: r'$120.00',
        stockKey: 'Fragrance',
        imageAsset: '',
        accentColor: Colors.purple,
        availability: ItemAvailability.active,
      ),
      item_models.InventoryItemModel(
        id: 'gift-2',
        titleKey: 'Studio Headphones',
        name: 'Studio Headphones',
        price: r'$199.00',
        stockKey: 'Audio',
        imageAsset: '',
        accentColor: Colors.blue,
        availability: ItemAvailability.active,
      ),
    ];
  }

  @override
  Future<item_models.InventoryItemModel?> createItem(item_models.CreateItemRequestModel request) async {
    return null;
  }

  @override
  Future<item_models.InventoryItemModel?> getItemDetails(String id) async {
    return null;
  }

  @override
  Future<item_models.InventoryItemModel?> updateAvailability({
    required String id,
    required bool isActive,
  }) async {
    return null;
  }

  @override
  Future<item_models.InventoryItemModel?> updateItem({
    required String id,
    required item_models.UpdateItemRequestModel request,
  }) async {
    return null;
  }

  @override
  Future<bool> deleteItem(String id) async => false;
}
