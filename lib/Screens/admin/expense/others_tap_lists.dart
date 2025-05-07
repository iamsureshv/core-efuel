import 'dart:convert';

import 'package:efuelsoft/Screens/admin/expense/view_other_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/Screens/admin/sales/view_registered_sales_screen.dart';
import 'package:efuelsoft/model/expenses_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class OthersTabListsScreen extends ConsumerStatefulWidget {
  const OthersTabListsScreen({super.key});

  @override
  ConsumerState<OthersTabListsScreen> createState() =>
      _OthersTabListsScreenState();
}

class _OthersTabListsScreenState extends ConsumerState<OthersTabListsScreen> {
  // final List<String> months = [
  //   "January",
  //   "February",
  //   "March",
  //   "April",
  //   "May",
  //   "June",
  //   "July",
  //   "August",
  //   "September",
  //   "October",
  //   "November",
  //   "December"
  // ];

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      // 'year': "2025",
      'id': "33",
      'partUrl': NetworkUrl.otherExpensesListUrl,
    });

    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedStatusProvider);

    final expenseList = ref.watch(getExpansesListProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
        child: expenseList.when(
          data: (purchaseList) {
            if (purchaseList.isEmpty) {
              return Center(
                child: Text(
                  "No expenses available",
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

            // purchaseList = purchaseList
            //     .map((monthData) {
            //       // If no month selected, use the original list
            //       final useOriginalList =
            //           selectedMonth == null || selectedMonth.trim().isEmpty;

            //       final filteredPurchases = useOriginalList
            //           ? (monthData.expenseList ?? <ExpenseList>[])
            //           : (monthData.month?.split("-").first.toLowerCase() ==
            //                   selectedMonth.toLowerCase()
            //               ? (monthData.expenseList ?? <ExpenseList>[])
            //               : <ExpenseList>[]);

            //       filteredPurchases.sort((a, b) {
            //         DateTime dateA = DateFormat("dd-MM-yyyy")
            //             .parse(a.expenseDate ?? "01-01-1970");
            //         DateTime dateB = DateFormat("dd-MM-yyyy")
            //             .parse(b.expenseDate ?? "01-01-1970");
            //         return dateB.compareTo(dateA);
            //       });

            //       return monthData.copyWith(expenseList: filteredPurchases);
            //     })
            //     .where((monthData) => monthData.expenseList?.isNotEmpty == true)
            //     .toList();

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
                      (monthData.expenseList ?? <ExpenseList>[])
                          .where((expense) {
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
                  "No expenses available",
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
                                vertical: Constant.SIZE_08),
                            child: Container(
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              child: ListTile(
                                title: Text(
                                  request.title ?? "",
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
                                      "${request.amount.toString()}" ?? "0.0",
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18,
                                      ),
                                    ),
                                    Text(
                                      request.expenseDate ?? "",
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
                                  ref.invalidate(viewOtherExpansesListProvider);
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    barrierColor: Colors.black54,
                                    builder: (context) => FuelInputDialog(
                                      fuelType: 'Ravi',
                                      child: ViewOtherExpensesBottomSheet(
                                        id: request.expenseId ?? 0,
                                        header: "",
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
          error: (error, stackTrace) => Center(
            child: Text(
              "Error loading data",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatDate(String date) {
  try {
    final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
    return DateFormat("dd-MM-yyyy").format(parsedDate);
  } catch (e) {
    return date;
  }
}

// Data Model
class StockEntry {
  final String date;
  final List<double> values;
  StockEntry({required this.date, required this.values});
}

// Month Section Widget
class _MonthSection extends StatelessWidget {
  final String month;
  final List<StockEntry> entries;

  const _MonthSection({
    required this.month,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(month,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        ...entries.map((entry) => _StockItem(entry: entry)).toList(),
      ],
    );
  }
}

// Individual List Tile
class _StockItem extends StatelessWidget {
  final StockEntry entry;

  const _StockItem({required this.entry});

  @override
  Widget build(BuildContext context) {
    final valueStyles = [
      const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.purple, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.pink, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.date,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            ...entry.values.asMap().entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  e.value.toStringAsFixed(2),
                  style: valueStyles[e.key],
                ),
              );
            }).toList(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
