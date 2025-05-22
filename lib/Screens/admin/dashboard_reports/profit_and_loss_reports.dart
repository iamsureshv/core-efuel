import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class ProfitAndLossReportsScreen extends ConsumerStatefulWidget {
  const ProfitAndLossReportsScreen({super.key});

  @override
  ConsumerState<ProfitAndLossReportsScreen> createState() =>
      _ProfitAndLossReportsScreenState();
}

enum StockTab { fuel, nonFuel }

enum SalesTab { sales, purchase }

class _ProfitAndLossReportsScreenState
    extends ConsumerState<ProfitAndLossReportsScreen> {
  StockTab selectedStockTab = StockTab.fuel;
  SalesTab selectedSalesTab = SalesTab.sales;

  final months = ['Jan', 'Feb', 'Mar', 'April', 'May'];
  final salesData = [55.0, 75.0, 80.0, 65.0, 55.0];
  final purchaseData = [65.0, 30.0, 35.0, 35.0, 35.0];

  final salesDataList = [
    {'date': 'Sales Volume', 'amount': '10 KL'},
    {'date': 'Stock Volume', 'amount': '8 KL'},
    {'date': 'Sales Margin', 'amount': '2000'},
    {'date': 'Dealer Margin', 'amount': '5000'},
    {'date': 'Expanse', 'amount': '8000'},
    {'date': 'Profit/Loss', 'amount': '100000'},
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
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  const SizedBox(height: 12),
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
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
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
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: EdgeInsets.all(10),
              child: Column(
                children: [
                  const SizedBox(height: 12),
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
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
