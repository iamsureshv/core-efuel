import 'package:efuelsoft/Screens/admin/expense/others_tap_lists.dart';
import 'package:efuelsoft/Screens/admin/expense/view_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/rejected_sales_calculation_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';

enum StockTab { expanse, others }

class ExpanseTabsScreen extends ConsumerStatefulWidget {
  const ExpanseTabsScreen({super.key});

  @override
  ConsumerState<ExpanseTabsScreen> createState() => _ExpanseTabsScreenState();
}

class _ExpanseTabsScreenState extends ConsumerState<ExpanseTabsScreen> {
  StockTab selectedTab = StockTab.expanse;

  String? selectedMonth;
  String? selectedStatus = "Pending";

  final List<String> statusList = ["Approved", "Pending", "Rejected"];

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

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
                                selectedTab = StockTab.expanse;
                                selectedMonth = null;
                                selectedStatus = null;
                              });
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: selectedTab == StockTab.expanse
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
                                selectedTab == StockTab.expanse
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
                                selectedTab = StockTab.others;
                                selectedMonth = null;
                                selectedStatus = null;
                              });
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: selectedTab == StockTab.others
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
                                selectedTab == StockTab.others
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
                      SizedBox(width: Constant.SIZE_10),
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
                    ],
                  ),
                ),

                // Tab content
                Expanded(
                  child: selectedTab == StockTab.expanse
                      ? _buildexpanseTab(ref)
                      : const OthersTabListsScreen(),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
          ),
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            ref.invalidate(commonFormFieldsValidationProvider);
            if (selectedTab == StockTab.others) {
              showDialog(
                context: context,
                barrierDismissible: false,
                barrierColor: Colors.black54,
                builder: (context) => const FuelInputDialog(
                  fuelType: '',
                  child: AddOtherDGFuellingBottomSheet(
                      header: "Add Expense", isEdit: false),
                ),
              );
            } else {
              _showFuelInputBottomSheet(
                context,
                "Add DG Fuelling",
              );
            }
          },
          child: const Icon(Icons.add, size: 30),
        ),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String filename) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: '',
        child: AddDGFuellingBottomSheet(header: filename, isEdit: false),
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

  Widget _buildexpanseTab(WidgetRef ref) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.expensesListUrl,
    });

    final expenseList = ref.watch(getExpansesListProvider(params));
    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedExpensesStatusProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: expenseList.when(
        data: (purchaseList) {
          if (purchaseList.isEmpty) {
            return Center(child: _buildEmptyState(context));
          }

          purchaseList = purchaseList
              .map((monthData) {
                final useOriginalMonth =
                    selectedMonth == null || selectedMonth.trim().isEmpty;

                final useOriginalStatus =
                    selectedStatus == null || selectedStatus.trim().isEmpty;

                final isMonthMatch = useOriginalMonth ||
                    (monthData.month?.split("-").first.toLowerCase() ==
                        selectedMonth.toLowerCase());

                final filteredPurchases =
                    (monthData.expenseList ?? <ExpenseList>[]).where((expense) {
                  // Filter by month
                  if (!isMonthMatch) return false;

                  // Filter by status
                  if (useOriginalStatus) return true;

                  final expenseStatus = expense.status?.toLowerCase() ?? '';
                  final status = selectedStatus.toLowerCase();
                  if (status == "approved") {
                    return expenseStatus == "approved";
                  } else if (status == "pending") {
                    return expenseStatus == "pending";
                  } else {
                    return expenseStatus == status;
                  }
                }).toList();

                filteredPurchases.sort((a, b) {
                  DateTime dateA = DateFormat("dd-MM-yyyy")
                      .parse(a.createdDate ?? "01-01-1970");
                  DateTime dateB = DateFormat("dd-MM-yyyy")
                      .parse(b.createdDate ?? "01-01-1970");
                  return dateB.compareTo(dateA);
                });

                return monthData.copyWith(expenseList: filteredPurchases);
              })
              .where((monthData) => monthData.expenseList?.isNotEmpty == true)
              .toList();

          if (purchaseList.isEmpty) {
            return Center(
              child: Text(
                "No Expenses available",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            );
          }

          // Build ListView
          return ListView.builder(
            itemCount: purchaseList.length,
            itemBuilder: (context, monthIndex) {
              final monthData = purchaseList[monthIndex];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration:
                        AppStyles.listCardHeaderContainerDecoration(context),
                    child: Text(
                      monthData.month ?? "Unknown Month",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                  // Expenses List
                  SizedBox(height: Constant.SIZE_05),
                  ...monthData.expenseList?.map<Widget>((request) {
                        return Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: Constant.SIZE_02),
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                vertical: Constant.SIZE_05),
                            decoration:
                                AppStyles.listCardContainerDecoration(context),
                            child: ListTile(
                              title: Text(
                                Utils.toSlashDateFormat(
                                    request.createdDate ?? ""),
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_18,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    request.createdBy ?? "",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_SECONDARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    request.status ?? "",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Utils.handleStatusColor(
                                          request.status ?? ""),
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SvgPicture.asset(
                                      ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                ],
                              ),
                              onTap: () {
                                ref.invalidate(viewExpansesListProvider);

                                if (request.status == "Rejected") {
                                  // Utils.printLog(
                                  //     "Rejected  Reso ${request.rejectionReason}");
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(
                                              Constant.CONTAINER_SIZE_20)),
                                    ),
                                    backgroundColor: Constant.WHITE_SECONDARY,
                                    builder: (context) {
                                      return ViewRejectedSalesCalculationBottomSheet(
                                          shiftList:
                                              request.rejectionReason ?? "");
                                    },
                                  );
                                } else {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    barrierColor: Colors.black54,
                                    builder: (context) => FuelInputDialog(
                                      fuelType: '',
                                      child: ViewDGFuellingBottomSheet(
                                        id: request.expenseId ?? 0,
                                        header: request.status == "Approved"
                                            ? "DG Fueling Details"
                                            : "Pending Approval DG Fueling",
                                        status: request.status ?? "",
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        );
                      }).toList() ??
                      [],
                  SizedBox(height: Constant.SIZE_08),
                ],
              );
            },
          );
        },
        loading: () => Center(child: ColorLoader3()),
        error: (error, stack) => Center(
          child: Text(
            "No Expenses available",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "No DG Fuel Pending Approval",
                textAlign: TextAlign.center,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.invalidate(selectedImageProvider);
            
                  // NavUtil.navigateToPushScreen(
                  //     context,
                  //     DispensingUnitFormScreen(
                  //         isEdit: false, isFirstTime: widget.isFirstTime));
                },
                style: AppStyles.alertBoxButtonStyle(),
                icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
                label: Text(
                  "Add DG Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
