import 'package:efuelsoft/Screens/admin/expense/dg_fueling_tab_list.dart';
import 'package:efuelsoft/Screens/admin/expense/others_tap_lists.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';

enum ExpenseTab { expanse, others }

class ExpanseTabsScreen extends ConsumerStatefulWidget {
  const ExpanseTabsScreen({super.key});

  @override
  ConsumerState<ExpanseTabsScreen> createState() => _ExpanseTabsScreenState();
}

class _ExpanseTabsScreenState extends ConsumerState<ExpanseTabsScreen> {
  ExpenseTab selectedTab = ExpenseTab.expanse;

  String? selectedMonth;
  String? selectedStatus = "Pending";

  final List<String> statusList = ["Approved", "Pending", "Rejected"];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        ref.invalidate(selectedExpensesStatusProvider);
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () {
              ref.invalidate(selectedExpensesStatusProvider);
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
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: TextButton(
                            onPressed: () {
                              ref.read(selectedFilterProvider.notifier).state =
                                  '';
                              ref
                                  .read(selectedExpensesStatusProvider.notifier)
                                  .state = '';

                              ref.invalidate(selectedFilterProvider);
                              ref.invalidate(selectedExpensesStatusProvider);
                              setState(() {
                                selectedTab = ExpenseTab.expanse;
                                selectedMonth = null;
                                selectedStatus = null;
                              });
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: selectedTab == ExpenseTab.expanse
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'DG Fuel',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedTab == ExpenseTab.expanse
                                    ? Constant.WHITE_PRIMARY
                                    : Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: TextButton(
                            onPressed: () {
                              ref.read(selectedFilterProvider.notifier).state =
                                  '';
                              ref
                                  .read(selectedExpensesStatusProvider.notifier)
                                  .state = '';

                              ref.invalidate(selectedFilterProvider);
                              ref.invalidate(selectedExpensesStatusProvider);
                              ref.invalidate(getExpansesListProvider);
                              setState(() {
                                selectedTab = ExpenseTab.others;
                                selectedMonth = null;
                                selectedStatus = null;
                              });
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: selectedTab == ExpenseTab.others
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Others',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedTab == ExpenseTab.others
                                    ? Constant.WHITE_PRIMARY
                                    : Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Status",
                            items: statusList,
                            selectedValue: selectedStatus,
                            selectedFilter:
                                selectedStatus != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Status $value");
                              ref
                                  .read(selectedExpensesStatusProvider.notifier)
                                  .state = value;
                              setState(
                                () {
                                  selectedStatus = value;
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.SIZE_10),
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Month",
                            items: ListUtil.monthList,
                            selectedValue: selectedMonth,
                            selectedFilter:
                                selectedMonth != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Montsh $value");
                              ref.read(selectedFilterProvider.notifier).state =
                                  value;
                              setState(() {
                                selectedMonth = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab content
                Expanded(
                  child: selectedTab == ExpenseTab.expanse
                      ? DgFuelingTabListScreen(
                          selectedTab: selectedTab,
                        )
                      : OthersTabListsScreen(selectedTab: selectedTab),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return GestureDetector(
      onTap: () {
        showSelectionBottomSheet(
          context: context,
          title: title,
          items: items,
          selectedFilter: selectedFilter,
          selectedValue: selectedValue,
          onItemSelected: onItemSelected,
        );
      },
      child: Container(
        height: 30,
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? Constant.GREEN_SECONDARY
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(selectedValue ?? title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis),
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      if (title == "Status") {
                        setState(() {
                          ref
                              .read(selectedExpensesStatusProvider.notifier)
                              .state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(
                          () {
                            selectedMonth = null;

                            ref.read(selectedFilterProvider.notifier).state =
                                '';
                          },
                        );
                      }
                    },
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      showSelectionBottomSheet(
                        context: context,
                        title: title,
                        items: items,
                        selectedFilter: selectedFilter,
                        selectedValue: selectedValue,
                        onItemSelected: onItemSelected,
                      );
                    },
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
