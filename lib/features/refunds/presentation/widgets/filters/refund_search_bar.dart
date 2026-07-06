import 'dart:async';

import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundSearchBar extends StatefulWidget {
  const RefundSearchBar({super.key});

  @override
  State<RefundSearchBar> createState() => _RefundSearchBarState();
}

class _RefundSearchBarState extends State<RefundSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      RefundsController.find.updateSearchQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RefundsController>(
      builder: (RefundsController controller) {
        if (_searchController.text != (controller.searchQuery ?? '')) {
          _searchController.text = controller.searchQuery ?? '';
          _searchController.selection = TextSelection.collapsed(offset: _searchController.text.length);
        }

        return SizedBox(
          height: 52.sp,
          child: TextFormField(
            key: const ValueKey<String>('refund_search_field'),
            controller: _searchController,
            onChanged: _onSearchChanged,
            onFieldSubmitted: RefundsController.find.updateSearchQuery,
            textInputAction: TextInputAction.search,
            onTapOutside: (PointerDownEvent event) => FocusScope.of(context).unfocus(),
            style: context.font14.copyWith(fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'search_refunds'.tr,
              prefixIcon: Icon(Iconsax.search_normal_1, color: context.theme.hintColor, size: 20.sp),
            ),
          ),
        );
      },
    );
  }
}
