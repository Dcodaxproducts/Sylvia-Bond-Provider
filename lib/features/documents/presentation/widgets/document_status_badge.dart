import 'package:sylvia_bond_provider/features/documents/data/enum/document_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentStatusBadge extends StatelessWidget {
  final DocumentStatus status;

  const DocumentStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('document_status_${status.apiValue.toLowerCase()}'),
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
      decoration: BoxDecoration(color: status.color.withValues(alpha: 0.12), borderRadius: AppRadius.r100),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(status.icon, size: 14.sp, color: status.color),
          SizedBox(width: 4.sp),
          Text(
            status.labelKey.tr,
            style: context.font12.copyWith(color: status.color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
