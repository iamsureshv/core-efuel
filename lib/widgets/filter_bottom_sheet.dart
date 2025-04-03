import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedFiltersProvider = StateProvider<Map<String, String>>((ref) => {});
final originalFiltersProvider = StateProvider<Map<String, String>>((ref) => {});

final selectedCategoryProvider =
    StateProvider<String>((ref) => "Credit Status");

final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);

class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  _FilterBottomSheetState createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late Map<String, String> tempSelectedFilters;
  final Map<String, List<String>> filterOptions = {
    "Credit Status": ["Pending/Approved", "Rejected", "Completed"],
    "Stock": ["Fuel", "Non Fuel"],
    "Month": [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ]
  };

  @override
  void initState() {
    super.initState();
    tempSelectedFilters = Map.from(ref.read(selectedFiltersProvider));
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedFilters = ref.watch(selectedFiltersProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      height: 400,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref),
          const Divider(),
          Expanded(
            child: Row(
              children: [
                _buildFilterCategories(context, ref),
                const VerticalDivider(width: 1, color: Colors.black26),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: _buildFilterOptions(
                      context, ref, selectedCategory, selectedFilters),
                ),
              ],
            ),
          ),
          _buildContinueButton(context, selectedFilters),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 35,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Filters",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                tempSelectedFilters.clear();
                ref.read(selectedFiltersProvider.notifier).state = {};
                ref.read(originalFiltersProvider.notifier).state = {};
              });
              NavUtil.onBackPressed(context);
            },
            child: Text(
              "Clear All",
              style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFilterCategories(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    return Expanded(
      flex: 1,
      child: ListView(
        children: filterOptions.keys.map((category) {
          bool isSelected = selectedCategory == category;
          return GestureDetector(
            onTap: () =>
                ref.read(selectedCategoryProvider.notifier).state = category,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color:
                    isSelected ? Colors.green.withOpacity(0.1) : Colors.white,
                border: Border(
                    left: BorderSide(
                        color: isSelected ? Colors.green : Colors.transparent,
                        width: 3)),
              ),
              child: Center(
                child: Text(
                  category,
                  style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.GREEN_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      isSelected
                          ? Constant.FONT_WEIGHT_500
                          : Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterOptions(BuildContext context, WidgetRef ref,
      String selectedCategory, Map<String, String> selectedFilters) {
    int currentYear = DateTime.now().year;
    List<String> yearOptions = [
      (currentYear - 1).toString(),
      currentYear.toString(),
      (currentYear + 1).toString()
    ];
    int selectedYear = ref.watch(selectedYearProvider);

    List<String> options = filterOptions[selectedCategory] ?? [];

    return Expanded(
      flex: 2,
      child: Column(
        children: [
          if (selectedCategory == "Month") ...[
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: yearOptions.map((year) {
                  bool isSelected = selectedYear.toString() == year;
                  return GestureDetector(
                    onTap: () {
                      ref.read(selectedYearProvider.notifier).state =
                          int.parse(year);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: isSelected
                              ? BorderSide(
                                  color: Constant.BLACK_PRIMARY,
                                  width: Constant.SIZE_01)
                              : BorderSide(
                                  color: Colors.transparent,
                                  width: Constant.SIZE_01),
                        ),
                      ),
                      child: Text(
                        year,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
          // Month selection
          Expanded(
            child: ListView(
              children: options.map((option) {
                return RadioListTile<String>(
                  title: Text(
                    option,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  value: option,
                  groupValue: selectedFilters[selectedCategory],
                  onChanged: (value) {
                    ref.read(selectedFiltersProvider.notifier).state = {
                      ...ref.read(selectedFiltersProvider),
                      selectedCategory: value!,
                    };
                  },
                  dense: true,
                  visualDensity:
                      const VisualDensity(horizontal: -4, vertical: -4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeColor: Constant.GREEN_PRIMARY,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton(
      BuildContext context, Map<String, String> selectedFilters) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            final selectedYear = ref.read(selectedYearProvider);

            final formattedFilters = {
              ...selectedFilters,
              if (selectedFilters.containsKey("Month"))
                "Month": "${selectedFilters["Month"]}-$selectedYear",
            };

            // Store the formatted filters in the provider
            ref.read(originalFiltersProvider.notifier).state = formattedFilters;

            if (formattedFilters.isNotEmpty) {
              Navigator.pop(context);
            }
          },
          style: AppStyles.alertBoxButtonStyle(),
          child: Text(
            StringsUtil.CONTINUE_LABEL,
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      ),
    );
  }
}
