import 'package:efuelsoft/common/app_imports.dart';

enum ExpenseTab { expanse, others }

class ExpanseTabsScreen extends ConsumerStatefulWidget {
  const ExpanseTabsScreen({super.key});

  @override
  ConsumerState<ExpanseTabsScreen> createState() => _ExpanseTabsScreenState();
}

class _ExpanseTabsScreenState extends ConsumerState<ExpanseTabsScreen> {
  ExpenseTab selectedTab = ExpenseTab.expanse;
  String? selectedMonth;
  String? selectedStatus;

  final List<String> statusList = ["Approved", "Pending", "Rejected"];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _resetFilters();
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () {
              _resetFilters();
              NavUtil.navigateToPushScreen(context, const DrawerScreen());
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          title: "Expense",
          backgroundColor: Constant.WHITE_SECONDARY,
        ),
        body: SafeArea(
          child: Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                _buildTabs(context),
                _buildFilterRow(context),
                Expanded(
                  child: selectedTab == ExpenseTab.expanse
                      ? DgFuelingTabListScreen(selectedTab: selectedTab)
                      : OthersTabListsScreen(selectedTab: selectedTab),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_25),
      ),
      child: Row(
        children: [
          _buildTabButton(context, "DG Fuel", ExpenseTab.expanse),
          _buildTabButton(context, "Others", ExpenseTab.others),
        ],
      ),
    );
  }

  Widget _buildTabButton(
      BuildContext context, String title, ExpenseTab tabType) {
    final bool isSelected = selectedTab == tabType;

    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
        child: TextButton(
          onPressed: () {
            _onTabSelected(tabType);
          },
          style: TextButton.styleFrom(
            backgroundColor:
                isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_25),
            ),
          ),
          child: Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Row(
        children: [
          Expanded(
            child: _buildSelectionField(
              context: context,
              title: "Status",
              items: statusList,
              selectedValue: selectedStatus,
              onItemSelected: (value) {
                ref.read(selectedExpensesStatusProvider.notifier).state = value;
                setState(() => selectedStatus = value);
              },
            ),
          ),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
            child: _buildSelectionField(
              context: context,
              title: "Select Month",
              items: ListUtil.monthList,
              selectedValue: selectedMonth,
              onItemSelected: (value) {
                ref.read(selectedFilterProvider.notifier).state = value;
                setState(() => selectedMonth = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    final bool hasSelection = selectedValue != null && selectedValue.isNotEmpty;

    return GestureDetector(
      onTap: () => _showFilterSheet(
        context: context,
        title: title,
        items: items,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
      ),
      child: Container(
        height: Constant.CONTAINER_SIZE_38,
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
        decoration: BoxDecoration(
          color:
              hasSelection ? Constant.GREEN_SECONDARY : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
                textAlign: TextAlign.left,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: () {
                if (hasSelection) {
                  _clearFilter(title);
                } else {
                  _showFilterSheet(
                    context: context,
                    title: title,
                    items: items,
                    selectedValue: selectedValue,
                    onItemSelected: onItemSelected,
                  );
                }
              },
              child: SizedBox(
                height: Constant.SIZE_10,
                width: Constant.SIZE_10,
                child: SvgPicture.asset(
                  hasSelection
                      ? ImageAndSvgUtils.CLOSE_SVG
                      : ImageAndSvgUtils.ARROW_DOWN_SVG,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetFilters() {
    ref.invalidate(selectedExpensesStatusProvider);
    ref.invalidate(selectedFilterProvider);
    ref.invalidate(getExpansesListProvider);
    setState(() {
      selectedMonth = null;
      selectedStatus = null;
    });
  }

  void _onTabSelected(ExpenseTab tab) {
    _resetFilters();
    setState(() => selectedTab = tab);
  }

  void _clearFilter(String title) {
    setState(() {
      if (title == "Status") {
        ref.read(selectedExpensesStatusProvider.notifier).state = '';
        selectedStatus = null;
      } else {
        ref.read(selectedFilterProvider.notifier).state = '';
        selectedMonth = null;
      }
    });
  }

  void _showFilterSheet({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    showSelectionBottomSheet(
      context: context,
      title: title,
      items: items,
      selectedFilter: selectedValue != null,
      selectedValue: selectedValue,
      onItemSelected: onItemSelected,
    );
  }
}
