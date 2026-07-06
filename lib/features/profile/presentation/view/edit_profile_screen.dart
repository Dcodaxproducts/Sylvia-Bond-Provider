import 'package:image_picker/image_picker.dart';
import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/widgets/edit_profile_form.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/widgets/profile_avatar_picker.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/widgets/profile_avatar_source_sheet.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _selectAvatar() async {
    final ImageSource? source = await ProfileAvatarSourceSheet.show();
    if (source == null) return;

    final XFile? image = await _imagePicker.pickImage(source: source, maxWidth: 1024, imageQuality: 85);
    if (image == null) return;

    final UploadResultModel? result = await UploadsController.find.uploadFile(
      UploadFileModel(
        folder: UploadFolder.providerAvatars,
        fileName: _fileNameFor(image),
        contentType: _contentTypeFor(image),
        bytes: await image.readAsBytes(),
      ),
    );
    if (result == null) {
      AppToast.error('avatar_upload_failed');
      return;
    }

    final bool saved = await ProfileController.find.updateProfile(
      request: ProfileRequestModel(avatarUrl: result.publicUrl),
    );
    if (saved) AppToast.success('avatar_updated');
  }

  String _fileNameFor(XFile image) {
    final String name = image.name.trim();
    if (name.isNotEmpty) return name;
    final List<String> pathParts = image.path.split('/');
    final String pathName = pathParts.isEmpty ? '' : pathParts.last.trim();
    return pathName.isEmpty ? 'provider-avatar.jpg' : pathName;
  }

  String _contentTypeFor(XFile image) {
    final String? mimeType = image.mimeType;
    if (mimeType != null && mimeType.trim().isNotEmpty) return mimeType;

    final String fileName = _fileNameFor(image).toLowerCase();
    if (fileName.endsWith('.png')) return 'image/png';
    if (fileName.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Widget build(BuildContext context) {
    return AppRouteScaffold(
      titleKey: 'edit_profile',
      child: GetBuilder<ProfileController>(
        autoRemove: false,
        builder: (ProfileController controller) {
          if (controller.isInitialLoading) {
            return SingleChildScrollView(
              padding: AppPadding.screen,
              child: const InitialLoadingSkeleton(
                key: ValueKey<String>('edit_profile_initial_shimmer'),
                cardCount: 4,
              ),
            );
          }

          return Column(
            children: <Widget>[
              Padding(
                padding: AppPadding.screen.copyWith(bottom: 0),
                child: GetBuilder<UploadsController>(
                  autoRemove: false,
                  builder: (UploadsController uploadsController) => ProfileAvatarPicker(
                    avatarUrl: controller.profile.avatarUrl,
                    isLoading: uploadsController.isUploading,
                    onTap: _selectAvatar,
                  ),
                ),
              ),
              SizedBox(height: 24.sp),
              Expanded(child: EditProfileForm(profile: controller.profile)),
            ],
          );
        },
      ),
    );
  }
}
