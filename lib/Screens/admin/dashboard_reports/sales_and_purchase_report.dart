import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class SalesAndPurchaseReportsScreen extends ConsumerStatefulWidget {
  const SalesAndPurchaseReportsScreen({super.key});

  @override
  ConsumerState<SalesAndPurchaseReportsScreen> createState() =>
      _SalesAndPurchaseReportsScreenState();
}

enum StockTab { fuel, nonFuel }

enum SalesTab { sales, purchase }

class _SalesAndPurchaseReportsScreenState
    extends ConsumerState<SalesAndPurchaseReportsScreen> {
  StockTab selectedStockTab = StockTab.fuel;
  SalesTab selectedSalesTab = SalesTab.sales;

  final months = ['Jan', 'Feb', 'Mar', 'April', 'May'];
  final salesData = [55.0, 75.0, 80.0, 65.0, 55.0];
  final purchaseData = [65.0, 30.0, 35.0, 35.0, 35.0];

  final salesDataList = [
    {'date': '01/01/2024', 'amount': '1 KL'},
    {'date': '02/01/2024', 'amount': '0.8 KL'},
    {'date': '03/01/2024', 'amount': '1 KL'},
    {'date': '04/01/2024', 'amount': '2 KL'},
    {'date': '05/01/2024', 'amount': '3 KL'},
  ];

  final List<String> monthsList = [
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
  String? selectedReport = 'Sales & Purchase';

  String? selectedMonth;
  String? selectedFuelType;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Constant.WHITE_SECONDARY,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: EdgeInsets.all(10),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(() => selectedStockTab = StockTab.fuel);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: selectedStockTab == StockTab.fuel
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Fuel',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedStockTab == StockTab.fuel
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
                              setState(
                                  () => selectedStockTab = StockTab.nonFuel);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedStockTab == StockTab.nonFuel
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Non-fuel',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedStockTab == StockTab.nonFuel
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

                  const SizedBox(height: 12),

                  // Filters

                  // Tab content
                  selectedStockTab == StockTab.fuel
                      ? Container(
                          height: 60,
                          child: Row(
                            children: [
                              Expanded(
                                child: buildDropdownField(
                                  context,
                                  label: "Fuel Type*",
                                  selectedValue: selectedFuelType ?? "",
                                  selecedType: "fuel_type",
                                  errorText: null,
                                  onSelected: (val) {
                                    setState(() => selectedFuelType = val);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  height: Constant.CONTAINER_SIZE_48,
                                  margin: EdgeInsets.only(
                                      bottom: Constant.CONTAINER_SIZE_10),
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Select Month",
                                    items: months,
                                    selectedValue: selectedMonth,
                                    selectedFilter:
                                        selectedMonth != null ? true : false,
                                    onItemSelected: (value) {
                                      Utils.printLog("Selected Month $value");
                                      setState(() {
                                        selectedMonth = value;
                                      });
                                    },
                                  ),
                                ),
                              )
                            ],
                          ),
                        )
                      : Container(
                          height: 60,
                          child: Row(
                            children: [
                              Expanded(
                                child: buildDropdownField(
                                  context,
                                  label: "Fuel Type*",
                                  selectedValue: selectedFuelType ?? "",
                                  selecedType: "fuel_type",
                                  errorText: null,
                                  onSelected: (val) {
                                    setState(() => selectedFuelType = val);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  height: Constant.CONTAINER_SIZE_48,
                                  margin: EdgeInsets.only(
                                      bottom: Constant.CONTAINER_SIZE_10),
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Select Month",
                                    items: months,
                                    selectedValue: selectedMonth,
                                    selectedFilter:
                                        selectedMonth != null ? true : false,
                                    onItemSelected: (value) {
                                      Utils.printLog("Selected Month $value");
                                      setState(() {
                                        selectedMonth = value;
                                      });
                                    },
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                  SizedBox(height: 12),
                  AspectRatio(
                    aspectRatio: 1.7,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 100,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (value, _) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10)),
                              interval: 20,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, _) => Text(
                                  months[value.toInt()],
                                  style: const TextStyle(fontSize: 12)),
                            ),
                          ),
                          rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: List.generate(months.length, (i) {
                          return BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                                toY: salesData[i],
                                color: Colors.green,
                                width: 10),
                            BarChartRodData(
                                toY: purchaseData[i],
                                color: Colors.black,
                                width: 10),
                          ]);
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Sales & Purchase Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.circle, color: Colors.green, size: 12),
                            SizedBox(width: 4),
                            Text("Sales",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.GREEN_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_12)),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text("55 KL",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.circle, color: Colors.black, size: 12),
                            SizedBox(width: 4),
                            Text("Purchase",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_12)),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text("65 KL",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: EdgeInsets.all(10),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(() => selectedSalesTab = SalesTab.sales);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedSalesTab == SalesTab.sales
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Sales',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedSalesTab == SalesTab.sales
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
                              setState(
                                  () => selectedSalesTab = SalesTab.purchase);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedSalesTab == SalesTab.purchase
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Purchase',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedSalesTab == SalesTab.purchase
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

                  const SizedBox(height: 12),

                  SizedBox(height: 12),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: salesDataList.length,
                    separatorBuilder: (context, index) => Divider(),
                    itemBuilder: (context, index) {
                      final item = salesDataList[index];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(item['date'] ?? '',
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_SECONDARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14)),
                          ),
                          Text(":"),
                          Expanded(
                            child: Align(
                              alignment: Alignment.topRight,
                              child: Text(item['amount'] ?? '',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w500,
                                      Constant.CONTAINER_SIZE_16)),
                            ),
                          ),
                        ],
                      );
                      //  Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     Text(item['date'] ?? ''),
                      //     const Text(':'),
                      //     Text(
                      //       item['amount'] ?? '',
                      //       style: TextStyle(fontWeight: FontWeight.bold),
                      //     ),
                      //   ],
                      // );
                    },
                  ),
                  // AspectRatio(
                  //   aspectRatio: 1.7,
                  //   child: BarChart(
                  //     BarChartData(
                  //       alignment: BarChartAlignment.spaceAround,
                  //       maxY: 100,
                  //       barTouchData: BarTouchData(enabled: false),
                  //       titlesData: FlTitlesData(
                  //         leftTitles: AxisTitles(
                  //           sideTitles: SideTitles(
                  //             showTitles: true,
                  //             reservedSize: 28,
                  //             getTitlesWidget: (value, _) => Text(
                  //                 value.toInt().toString(),
                  //                 style: const TextStyle(fontSize: 10)),
                  //             interval: 20,
                  //           ),
                  //         ),
                  //         bottomTitles: AxisTitles(
                  //           sideTitles: SideTitles(
                  //             showTitles: true,
                  //             getTitlesWidget: (value, _) => Text(
                  //                 months[value.toInt()],
                  //                 style: const TextStyle(fontSize: 12)),
                  //           ),
                  //         ),
                  //         rightTitles: AxisTitles(
                  //             sideTitles: SideTitles(showTitles: false)),
                  //         topTitles: AxisTitles(
                  //             sideTitles: SideTitles(showTitles: false)),
                  //       ),
                  //       barGroups: List.generate(months.length, (i) {
                  //         return BarChartGroupData(x: i, barRods: [
                  //           BarChartRodData(
                  //               toY: salesData[i],
                  //               color: Colors.green,
                  //               width: 10),
                  //           BarChartRodData(
                  //               toY: purchaseData[i],
                  //               color: Colors.black,
                  //               width: 10),
                  //         ]);
                  //       }),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required String? errorText,
      required Function(String) onSelected}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: false,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: errorText != null ? Colors.red : const Color(0xFF666666),
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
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
            height: 43,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF666666),
                width: 0.3,
              ),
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
                        onTap: () {},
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
                          child:
                              SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                        ),
                      )
              ],
            ),
          ),
        ),
      ],
    );
  }
}
