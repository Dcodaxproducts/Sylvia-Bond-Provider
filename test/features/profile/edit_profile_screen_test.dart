import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/view/edit_profile_screen.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    Get.lazyPut<ProfileController>(() => ProfileController(profileService: _RecordingProfileService()));
    Get.lazyPut<UploadsController>(() => UploadsController(uploadsService: const _FakeUploadsService()));
  });

  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  testWidgets('edit profile screen submits profile update through controller', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: EditProfileScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('edit_profile'), findsOneWidget);
    expect(find.text('Shafique'), findsOneWidget);
    expect(find.text('Provider'), findsOneWidget);
    expect(find.text('+15550109237'), findsOneWidget);
    final Finder avatarPicker = find.byKey(const ValueKey<String>('profile_avatar_picker'));
    expect(avatarPicker, findsOneWidget);
    expect(find.descendant(of: find.byType(Scrollable), matching: avatarPicker), findsNothing);

    await tester.enterText(find.byKey(const ValueKey<String>('edit_profile_first_name_field')), 'Updated');
    await tester.enterText(find.byKey(const ValueKey<String>('edit_profile_last_name_field')), 'Provider');
    await tester.enterText(find.byKey(const ValueKey<String>('edit_profile_phone_field')), '+15550109999');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('edit_profile_submit_button')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('edit_profile_submit_button')));
    await tester.pumpAndSettle();

    final ProfileController controller = ProfileController.find;
    final _RecordingProfileService service = controller.profileService as _RecordingProfileService;
    expect(service.requests.single.firstName, 'Updated');
    expect(service.requests.single.lastName, 'Provider');
    expect(service.requests.single.phone, '+15550109999');
    expect(controller.profile.phone, '+15550109999');
  });

  testWidgets('avatar tap opens image source picker sheet', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: EditProfileScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('profile_avatar_picker')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('profile_avatar_source_sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('profile_avatar_source_camera')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('profile_avatar_source_gallery')), findsOneWidget);
  });
}

class _RecordingProfileService implements ProfileService {
  final List<ProfileRequestModel> requests = <ProfileRequestModel>[];

  @override
  Future<ProfileModel> getProfile() async {
    return ProfileModel.empty().copyWith(
      nameKey: 'Shafique Provider',
      handle: 'shafiquecbl@gmail.com',
      firstName: 'Shafique',
      lastName: 'Provider',
      phone: '+15550109237',
    );
  }

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async {
    requests.add(request);
    return ProfileModel.empty().copyWith(
      nameKey: '${request.firstName} ${request.lastName}',
      handle: 'shafiquecbl@gmail.com',
      firstName: request.firstName,
      lastName: request.lastName,
      phone: request.phone,
      avatarUrl: request.avatarUrl,
    );
  }
}

class _FakeUploadsService implements UploadsService {
  const _FakeUploadsService();

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async =>
      const UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/avatar.png');
}
