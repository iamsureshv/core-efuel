import 'dart:convert';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfitAndLossReportsScreen extends ConsumerStatefulWidget {
  const ProfitAndLossReportsScreen({super.key});

  @override
  ConsumerState<ProfitAndLossReportsScreen> createState() =>
      _ProfitAndLossReportsScreenState();
}

class _ProfitAndLossReportsScreenState
    extends ConsumerState<ProfitAndLossReportsScreen> {
  int? _selectedMonthIndex;

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.dboardProfitAndLossUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardProfitAndLossProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          Expanded(
            child: profitAndLossAsyncValue.when(
              data: (model) {
                final fullDataList = model.data ?? [];

                if (fullDataList.isEmpty) {
                  return _buildErrorWidget(context);
                }

                _selectedMonthIndex ??= fullDataList.length - 1;
                _selectedMonthIndex =
                    _selectedMonthIndex!.clamp(0, fullDataList.length - 1);

                final months =
                    fullDataList.map((e) => e.monthYear ?? '').toList();
                final profitLossData = fullDataList
                    .map((e) => e.profitLossData?.profitLoss)
                    .toList();

                final validValues = profitLossData.whereType<double>().toList();
                final maxY = validValues.isEmpty
                    ? 10.0
                    : validValues.reduce((a, b) => a > b ? a : b);

                final selectedData = fullDataList[_selectedMonthIndex!];
                final selectedProfitLoss = selectedData.profitLossData;

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                        child: Column(
                          children: [
                            SizedBox(height: Constant.CONTAINER_SIZE_12),
                            _ProfitLossChart(
                              months: months,
                              profitLossData: profitLossData,
                              maxY: maxY,
                              selectedIndex: _selectedMonthIndex,
                              onMonthSelected: (index) {
                                setState(() => _selectedMonthIndex = index);
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_16),
                      if (selectedProfitLoss == null)
                        _buildNoDataFoundWidget(context)
                      else
                        _buildSelectedMonthDetail(context, selectedData),
                    ],
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (_, __) => _buildErrorWidget(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedMonthDetail(BuildContext context, dynamic profitData) {
    final data = profitData.profitLossData;
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow("Fuel Revenue", '₹${data?.totalFuelRevenue ?? 0}'),
          const DividerWidget(),
          _buildRow("Non-fuel Revenue", '₹${data?.totalNonFuelRevenue ?? 0}'),
          const DividerWidget(),
          _buildRow("Miscellaneous", '₹${data?.miscellaneous ?? 0}'),
          const DividerWidget(),
          _buildRow("Dealer Margin", '₹${data?.dealerMargin ?? 0}'),
          const DividerWidget(),
          _buildRow("Total Expense", '₹${data?.totalExpense ?? 0}'),
          const DividerWidget(),
          _buildRow("Profit/Loss", '₹${data?.profitLoss ?? 0}'),
        ],
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Constant.SIZE_04,
        horizontal: Constant.CONTAINER_SIZE_16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value.toString(),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "No profit/loss data available.",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildNoDataFoundWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Constant.CONTAINER_SIZE_20),
      child: Text(
        "No data found for selected month.",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_14,
        ),
      ),
    );
  }
}

// // ─────────────────────────────────────────────────────────────────────────────
// // ─────────────────────── Chart Widget (Private) ──────────────────────────────
// // ─────────────────────────────────────────────────────────────────────────────
class _ProfitLossChart extends StatelessWidget {
  final List<String> months;
  final List<double?> profitLossData;
  final double maxY;
  final int? selectedIndex;
  final Function(int) onMonthSelected;

  const _ProfitLossChart({
    required this.months,
    required this.profitLossData,
    required this.maxY,
    required this.selectedIndex,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final baseMaxY = maxY == 0 ? 10000 : maxY;
    final roundedMaxY = ((baseMaxY / 30000).ceil()) * 30000;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Amount header + Chart row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Amount header, rotated, centered vertically
            Container(
              height: 200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'Amount',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1.7,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: roundedMaxY.toDouble(),
                    minY: 0,
                    // barTouchData: BarTouchData(
                    //   enabled: true,
                    //   touchCallback: (event, response) {
                    //     if (!event.isInterestedForInteractions ||
                    //         response?.spot == null) {
                    //       return;
                    //     }
                    //     final index = response!.spot!.touchedBarGroupIndex;
                    //     if (index >= 0 && index < months.length) {
                    //       onMonthSelected(index);
                    //     }
                    //   },
                    // ),

                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                          // tooltipBgColor: Colors.grey.shade200,
                          // getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          //   return BarTooltipItem(
                          //     '${months[group.x]}: ${rod.toY.toStringAsFixed(0)}',
                          //     TextStyle(
                          //       color: Colors.black,
                          //       fontWeight: FontWeight.bold,
                          //     ),
                          //   );
                          // },
                          ),
                      touchCallback: (event, response) {
                        if (!event.isInterestedForInteractions ||
                            response?.spot == null) return;
                        final index = response!.spot!.touchedBarGroupIndex;
                        if (index >= 0 && index < months.length) {
                          onMonthSelected(index);
                        }
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: 30000,
                          getTitlesWidget: (value, _) {
                            if (value == 0) {
                              return Text(
                                '0',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_12,
                                ),
                              );
                            } else if (value % 30000 == 0) {
                              return Text(
                                '${(value / 1000).toInt()}k',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_12,
                                ),
                              );
                            } else {
                              return const SizedBox.shrink();
                            }
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            final index = value.toInt();
                            if (index >= months.length) {
                              return const SizedBox.shrink();
                            }
                            final isSelected = selectedIndex == index;
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                months[index].substring(0, 3),
                                style: TextStyle(
                                  fontSize: Constant.CONTAINER_SIZE_12,
                                  fontWeight: isSelected
                                      ? Constant.FONT_WEIGHT_500
                                      : Constant.FONT_WEIGHT_500,
                                  color: isSelected
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),

                    barGroups: List.generate(
                      months.length,
                      (i) {
                        final value = profitLossData[i];
                        final isSelected = i == selectedIndex;
                        final isProfit = (value ?? 0) >= 0;

                        return BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          // showingTooltipIndicators: isSelected ? [0] : [],
                          barRods: [
                            BarChartRodData(
                              toY: value ?? 0,
                              width: isSelected ? 14 : 10,
                              borderRadius: BorderRadius.circular(4),
                              color: isProfit
                                  ? Constant.GREEN_PRIMARY
                                  : Constant.RED_PRIMARY,
                              rodStackItems: isSelected
                                  ? [
                                      BarChartRodStackItem(
                                        0,
                                        value ?? 0,
                                        Colors.black.withOpacity(
                                            0.1), // light highlight underlay
                                      ),
                                    ]
                                  : [],
                            ),
// ],
//
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Months header centered under chart
        SizedBox(
          height: 30,
          child: Center(
            child: Text(
              'Months',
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
    );
  }
}
