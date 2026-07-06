import 'dart:async';

import 'package:intl/intl.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_sort_option.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/features/history/presentation/widgets/analytics/history_status_filter_tabs.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryOrderFilters extends StatefulWidget {
  const HistoryOrderFilters({super.key});

  @override
  State<HistoryOrderFilters> createState() => _HistoryOrderFiltersState();
}

class _HistoryOrderFiltersState extends State<HistoryOrderFilters> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      HistoryController.find.updateSearchQuery(value);
    });
  }

  Future<void> _resetFilters() async {
    _searchDebounce?.cancel();
    _searchController.clear();
    FocusScope.of(context).unfocus();
    await HistoryController.find.resetOrderFilters();
  }

  Future<void> _pickDateRange(HistoryController controller) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 3);
    final DateTime lastDate = DateTime(now.year + 1, 12, 31);
    final DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: controller.fromDate != null && controller.toDate != null
          ? DateTimeRange(start: controller.fromDate!, end: controller.toDate!)
          : null,
      helpText: 'date_range'.tr,
    );
    if (pickedRange == null) {
      return;
    }

    await controller.setDateRange(
      fromDate: DateTime.utc(pickedRange.start.year, pickedRange.start.month, pickedRange.start.day),
      toDate: DateTime.utc(pickedRange.end.year, pickedRange.end.month, pickedRange.end.day, 23, 59, 59, 999),
    );
  }

  String _dateRangeLabel(HistoryController controller) {
    if (controller.fromDate == null || controller.toDate == null) {
      return 'date_range'.tr;
    }

    final DateFormat formatter = DateFormat.MMMd();
    return '${formatter.format(controller.fromDate!)} - ${formatter.format(controller.toDate!)}';
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HistoryController>(
      autoRemove: false,
      builder: (HistoryController controller) {
        if (_searchController.text != (controller.searchQuery ?? '')) {
          _searchController.text = controller.searchQuery ?? '';
          _searchController.selection = TextSelection.collapsed(offset: _searchController.text.length);
        }

        return Column(
          key: const ValueKey<String>('history_order_filters'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 52.sp,
              child: TextFormField(
                key: const ValueKey<String>('history_search_field'),
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: HistoryController.find.updateSearchQuery,
                onTapOutside: (PointerDownEvent event) => FocusScope.of(context).unfocus(),
                style: context.font14.copyWith(fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  hintText: 'search_orders'.tr,
                  prefixIcon: Icon(Iconsax.search_normal_1, color: context.theme.hintColor, size: 20.sp),
                ),
              ),
            ),
            SizedBox(height: 14.sp),
            const HistoryStatusFilterTabs(),
            SizedBox(height: 14.sp),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  OutlinedButton.icon(
                    key: const ValueKey<String>('history_date_range_button'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, 36.sp),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
                      foregroundColor: context.theme.textTheme.bodyMedium?.color,
                      side: BorderSide(color: context.theme.dividerColor),
                      shape: AppRadius.r100Shape,
                    ),
                    onPressed: () => _pickDateRange(controller),
                    icon: Icon(Iconsax.calendar_1, size: 16.sp, color: AppColors.primary),
                    label: Text(
                      _dateRangeLabel(controller),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font12.copyWith(fontWeight: FontWeight.w400),
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  SizedBox(
                    width: 148.sp,
                    child: DropdownButtonFormField<HistorySortOption>(
                      key: const ValueKey<String>('history_sort_dropdown'),
                      isExpanded: true,
                      value: controller.selectedSortOption,
                      hint: Text(
                        'sort_by'.tr,
                        style: context.font12.copyWith(
                          color: context.theme.hintColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      dropdownColor: context.theme.cardColor,
                      style: context.font12.copyWith(
                        color: context.theme.textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: context.theme.cardColor,
                        contentPadding: EdgeInsetsDirectional.only(
                          start: 12.sp,
                          top: 8.sp,
                          end: 8.sp,
                          bottom: 8.sp,
                        ),
                        constraints: BoxConstraints(minHeight: 36.sp, maxHeight: 36.sp),
                      ),
                      icon: Icon(Iconsax.arrow_down_1, size: 16.sp, color: context.theme.hintColor),
                      items: HistorySortOption.values
                          .map(
                            (HistorySortOption option) => DropdownMenuItem<HistorySortOption>(
                              value: option,
                              child: Text(
                                option.labelKey.tr,
                                overflow: TextOverflow.ellipsis,
                                style: context.font12.copyWith(
                                  color: context.theme.textTheme.bodyMedium?.color,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (HistorySortOption? option) {
                        if (option == null) {
                          return;
                        }
                        controller.selectSortOption(option);
                      },
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  TextButton(
                    key: const ValueKey<String>('history_reset_filters_button'),
                    style: TextButton.styleFrom(
                      minimumSize: Size(0, 36.sp),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 8.sp),
                    ),
                    onPressed: _resetFilters,
                    child: Text('reset'.tr, style: context.font12.copyWith(color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            if (controller.isRefreshing) ...<Widget>[
              SizedBox(height: 10.sp),
              LinearProgressIndicator(
                minHeight: 2.sp,
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                color: AppColors.primary,
              ),
            ],
          ],
        );
      },
    );
  }
}
