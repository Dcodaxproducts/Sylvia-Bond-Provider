import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemMediaUpload extends StatelessWidget {
  final String pickerId;
  final UploadPickerChanged? onChanged;

  const ItemMediaUpload({this.pickerId = 'items_media', this.onChanged, super.key});

  @override
  Widget build(BuildContext context) {
    return UploadPicker(
      pickerId: pickerId,
      folder: UploadFolder.providerItemImages,
      titleKey: 'item_media',
      subtitleKey: 'item_media_subtitle',
      maxFiles: 5,
      onChanged: onChanged,
    );
  }
}
