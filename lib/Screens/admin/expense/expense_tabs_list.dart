import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/expense/add_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/expense/add_other_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/expense/others_tap_lists.dart';
import 'package:efuelsoft/Screens/admin/expense/view_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_fuel_types_data_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/Screens/admin/sales/daily_sales_register_list.dart';
import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/expenses_list_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

enum StockTab { expanse, others }

class ExpanseTabsScreen extends ConsumerStatefulWidget {
  const ExpanseTabsScreen({super.key});

  @override
  ConsumerState<ExpanseTabsScreen> createState() => _ExpanseTabsScreenState();
}

class _ExpanseTabsScreenState extends ConsumerState<ExpanseTabsScreen> {
  StockTab selectedTab = StockTab.expanse;
  bool _isLoading = false;

  String? selectedMonth;
  String? selectedStatus;
  // List<String> statusList = [];

  final List<String> months = [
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
  ];

  final List<String> statusList = ["Approved/Pending", "Rejected"];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () =>
              NavUtil.navigateToPushScreen(context, DashboardScreen()),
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
                      child: TextButton(
                        onPressed: () {
                          ref.read(selectedFilterProvider.notifier).state = '';
                          ref.read(selectedStatusProvider.notifier).state = '';

                          ref.invalidate(selectedFilterProvider);
                          ref.invalidate(selectedStatusProvider);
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
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          ref.read(selectedFilterProvider.notifier).state = '';
                          ref.read(selectedStatusProvider.notifier).state = '';

                          ref.invalidate(selectedFilterProvider);
                          ref.invalidate(selectedStatusProvider);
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
                        margin:
                            EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                        child: _buildSelectionField(
                          context: context,
                          title: "Select Month",
                          items: months,
                          selectedValue: selectedMonth,
                          selectedFilter: selectedMonth != null ? true : false,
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
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: Container(
                        height: Constant.CONTAINER_SIZE_40,
                        margin:
                            EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                        child: _buildSelectionField(
                          context: context,
                          title: "Status",
                          items: statusList,
                          selectedValue: selectedStatus,
                          selectedFilter: selectedStatus != null ? true : false,
                          onItemSelected: (value) {
                            Utils.printLog("Selected Status $value");
                            ref.read(selectedStatusProvider.notifier).state =
                                value;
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
          ref.invalidate(addExpensesProvider);
          if (selectedTab == StockTab.others) {
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              builder: (context) => FuelInputDialog(
                fuelType: 'Ravi',
                child: AddOtherDGFuellingBottomSheet(
                    header: "Add Expense", isEdit: false),
              ),
            );
          } else {
            _showFuelInputBottomSheet(
              context,
              "Add Expense",
            );
          }
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String filename) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: 'Ravi',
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
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? const Color(0xFFEAF7F1)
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
                          ref.read(selectedStatusProvider.notifier).state = '';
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
      'year': "2025",
      'id': "33",
      'partUrl': NetworkUrl.expensesListUrl,
    });

    final expenseList = ref.watch(getExpansesListProvider(params));
    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedStatusProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: expenseList.when(
        data: (purchaseList) {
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

          Utils.printLog("Selected Month $selectedMonth");
          Utils.printLog("Selected Status $selectedStatus");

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

                  if (status == "approved" || status == "pending") {
                    return expenseStatus == "approved/pending" ||
                        expenseStatus == "approved" ||
                        expenseStatus == "pending";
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
                    color: Constant.GREEN_SECONDARY,
                    child: Text(
                      monthData.month ?? "Unknown Month",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                  ),
                  // Expenses List
                  ...monthData.expenseList?.map<Widget>((request) {
                        return Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_10),
                          child: Container(
                            decoration:
                                AppStyles.listCardContainerDecoration(context),
                            child: ListTile(
                              title: Text(
                                request.createdBy ?? "",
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
                                    request.createdDate ?? "",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_SECONDARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: SvgPicture.asset(
                                  ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              onTap: () {
                                ref.invalidate(viewExpansesListProvider);
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  barrierColor: Colors.black54,
                                  builder: (context) => FuelInputDialog(
                                    fuelType: 'Ravi',
                                    child: ViewDGFuellingBottomSheet(
                                      id: request.expenseId ?? 0,
                                      header: "Pending Approval DG Fueling",
                                    ),
                                  ),
                                );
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
}
