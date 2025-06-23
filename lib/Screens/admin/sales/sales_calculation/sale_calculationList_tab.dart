import 'dart:convert';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_cal.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/sale_calculation_details_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CurrentStockTab extends ConsumerStatefulWidget {
  const CurrentStockTab({super.key});

  @override
  CurrentStockTabState createState() => CurrentStockTabState();
}

class CurrentStockTabState extends ConsumerState<CurrentStockTab> {
  String? selectedStatus;
  int? petrolPumpId;

  final List<String> credit = [
    "Pending/Approved",
    "Rejected",
  ];

  @override
  void initState() {
    super.initState();
    fetchpetrolPumpID();
  }

  fetchpetrolPumpID() async {
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');
    setState(() {
      petrolPumpId = pumpId;
    });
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
                  overflow: TextOverflow.ellipsis),
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      if (title == "Select Status") {
                        setState(() {
                          ref.read(selectedStatusProvider.notifier).state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(() {
                          ref.read(selectedMonthProvider.notifier).state =
                              'All';
                        });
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

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    var params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/last-six-months?petrolPumpId=$petrolPumpId",
    });

    final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: Constant.CONTAINER_SIZE_40,
                  margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                  child: _buildSelectionField(
                    context: context,
                    title: selectedMonth ?? "Select Month",
                    items: ListUtil.monthList,
                    selectedValue: selectedMonth,
                    selectedFilter: selectedMonth != 'All',
                    onItemSelected: (value) {
                      ref.read(selectedMonthProvider.notifier).state = value;
                    },
                  ),
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_10),
              Expanded(
                child: Container(
                  height: Constant.CONTAINER_SIZE_40,
                  margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                  child: _buildSelectionField(
                    context: context,
                    title: "Select Status",
                    items: credit,
                    selectedValue: selectedStatus,
                    selectedFilter: selectedStatus != null,
                    onItemSelected: (value) {
                      ref.read(selectedStatusProvider.notifier).state = value;
                      setState(() {
                        selectedStatus = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: nonFuelSaleDetails.when(
            data: (data) {
              final Map<String, List<Map<String, dynamic>>> fullList = {};

              data.dataByMonth.forEach((month, entries) {
                fullList[month] = entries.map((entry) {
                  return {
                    "id": entry.salesCalculationId.toString() ?? "",
                    "date": entry.date ?? "",
                    "user": entry.user ?? "",
                    "openingBalance": entry.openingBalance.toString() ?? "",
                    "status": entry.status ?? "Not Submitted"
                  };
                }).toList();
              });

              // Filtering
              final Map<String, List<Map<String, dynamic>>> filteredData = {};
              fullList.forEach((month, dates) {
                bool isMonthMatched = selectedMonth == "All" ||
                    month.toLowerCase() == "$selectedMonth 2025".toLowerCase();
                if (isMonthMatched) {
                  final filteredDates = dates.where((dateObj) {
                    if (selectedStatus == null || selectedStatus!.isEmpty) {
                      return true;
                    }
                    return dateObj["status"] == selectedStatus;
                  }).toList();
                  if (filteredDates.isNotEmpty) {
                    filteredData[month] = filteredDates;
                  }
                }
              });

              if (filteredData.isEmpty) {
                return Center(
                  child: Text(
                    "No Data Found",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_18),
                  ),
                );
              }

              // Build UI
              return ListView.builder(
                itemCount: filteredData.keys.length,
                padding:
                    EdgeInsets.only(top: Constant.SIZE_08, left: 5, right: 5),
                itemBuilder: (context, monthIndex) {
                  String month = filteredData.keys.elementAt(monthIndex);

                  // Capitalize the month name
                  String formattedMonth = month
                      .split(" ")
                      .map((e) =>
                          e[0].toUpperCase() + e.substring(1).toLowerCase())
                      .join(" ");

                  List<Map<String, dynamic>> salesList = filteredData[month]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: AppStyles.listCardHeaderContainerDecoration(
                            context),
                        padding: const EdgeInsets.all(12),
                        margin: EdgeInsets.symmetric(
                            vertical: Constant.SIZE_05, horizontal: 8),
                        child: Text(
                          formattedMonth,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_18,
                          ),
                        ),
                      ),
                      ...salesList.map((sale) {
                        return Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: 4.0, horizontal: Constant.SIZE_08),
                          child: GestureDetector(
                            onTap: () {
                              ref.invalidate(getNonFuelSaleProvider);

                              ref.read(editnonfuelsaleCal.notifier).state =
                                  false;
                              if (sale['status'] == "Not Submitted") {
                                NavUtil.navigateToPushScreen(
                                  context,
                                  CreateSalesCalculationPage(
                                    isEdit: false,
                                    openingBalance:
                                        sale['openingBalance'] ?? "0.0",
                                    saleDate: sale['date'] ?? "",
                                  ),
                                );
                              } else {
                                Utils.printLog(
                                    "Sales Calculation Id ${sale['id']}");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  SalesCalculationPage(
                                    id: sale['id'] ?? "",
                                    saleDate: sale['date'] ?? "",
                                    status: sale['status'] ?? "",
                                    managerName: sale['user'] ?? "",
                                    openingBalance:
                                        sale['openingBalance'] ?? "0.0",
                                  ),
                                );
                              }
                            },
                            child: Container(
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              child: ListTile(
                                title: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          sale['date'] ?? "",
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          sale['user'] ?? "N/A",
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (sale["status"] != null &&
                                        sale["status"].toString().isNotEmpty)
                                      Text(
                                        sale["status"] ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          sale["status"] == "Pending"
                                              ? Colors.orange
                                              : sale["status"] == "Approved"
                                                  ? Colors.green
                                                  : sale["status"] ==
                                                          "Not Submitted"
                                                      ? Constant.RED_PRIMARY
                                                      : Colors.black,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    SizedBox(width: Constant.SIZE_05),
                                    SvgPicture.asset(
                                        ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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
      ],
    );
  }
}
