// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';

// class ProfitAndLossReportsScreen extends ConsumerStatefulWidget {
//   const ProfitAndLossReportsScreen({super.key});

//   @override
//   ConsumerState<ProfitAndLossReportsScreen> createState() =>
//       _ProfitAndLossReportsScreenState();
// }

// class _ProfitAndLossReportsScreenState
//     extends ConsumerState<ProfitAndLossReportsScreen> {
//   int? _selectedMonthIndex;
//   // String? selectedMonth;
//   String? selectedYear = "2025";

//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   String? selectedMonth;
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     int currentMonthIndex = DateTime.now().month - 1;
//     selectedMonth = ListUtil.monthList[currentMonthIndex];
//   }

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//       _isInitialized = true;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }

//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'year': selectedYear ?? "2025",
//       'month': selectedMonth ?? "",
//       'partUrl': NetworkUrl.dboardProfitAndLossUrl,
//     });

//     final profitAndLossAsyncValue =
//         ref.watch(dashboardProfitAndLossProvider(params));

//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               color: Constant.WHITE_PRIMARY,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(Constant.CONTAINER_SIZE_20),
//                 topRight: Radius.circular(Constant.CONTAINER_SIZE_20),
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
//                   blurRadius: Constant.SIZE_02,
//                 ),
//               ],
//             ),
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
//             width: double.infinity,
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     _buildSelectionField(
//                       context: context,
//                       title: "Year",
//                       items: ListUtil.yearList,
//                       selectedValue: selectedYear,
//                       selectedFilter: selectedYear != null,
//                       onItemSelected: (value) => setState(() {
//                         selectedYear = value;
//                       }),
//                     ),
//                     SizedBox(width: Constant.SIZE_10),
//                     _buildSelectionField(
//                       context: context,
//                       title: "Month",
//                       items: ["All", ...ListUtil.monthList],
//                       selectedValue: selectedMonth,
//                       selectedFilter: selectedMonth != null,
//                       onItemSelected: (value) => setState(() {
//                         selectedMonth = value;
//                       }),
//                     ),
//                   ],
//                 ),
//                 Row(
//                   children: [
//                     TextButton.icon(
//                       iconAlignment: IconAlignment.start,
//                       onPressed: () {},
//                       label: Text(
//                         "Profit",
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_12),
//                       ),
//                       icon: const Icon(Icons.circle,
//                           size: 12, color: Constant.GREEN_PRIMARY),
//                     ),
//                     TextButton.icon(
//                       iconAlignment: IconAlignment.start,
//                       onPressed: () {},
//                       label: Text(
//                         "Loss",
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_12),
//                       ),
//                       icon: const Icon(Icons.circle,
//                           size: 12, color: Constant.RED_PRIMARY),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: profitAndLossAsyncValue.when(
//               data: (model) {
//                 final fullDataList = model.data ?? [];

//                 if (fullDataList.isEmpty) {
//                   return _buildErrorWidget(context);
//                 }

//                 _selectedMonthIndex ??= fullDataList.length - 1;
//                 _selectedMonthIndex =
//                     _selectedMonthIndex!.clamp(0, fullDataList.length - 1);

//                 final months = fullDataList.map((e) {
//                   final monthYear = e.monthYear ?? '';
//                   if (monthYear.contains('-')) {
//                     return monthYear.split('-')[0].substring(0, 3);
//                   }
//                   return monthYear.substring(0, 3);
//                 }).toList();

//                 Utils.printLog("Month List $months");
//                 final profitLossData = fullDataList
//                     .map((e) => e.profitLossData?.profitLoss)
//                     .toList();

//                 final validValues = profitLossData.whereType<double>().toList();
//                 final maxY = validValues.isEmpty
//                     ? 10.0
//                     : validValues.reduce((a, b) => a > b ? a : b);

//                 final selectedData = fullDataList[_selectedMonthIndex!];
//                 final selectedProfitLoss = selectedData.profitLossData;

//                 return SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Constant.WHITE_PRIMARY,
//                           borderRadius: BorderRadius.only(
//                             bottomLeft:
//                                 Radius.circular(Constant.CONTAINER_SIZE_20),
//                             bottomRight:
//                                 Radius.circular(Constant.CONTAINER_SIZE_20),
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Constant.WHITE_PRIMARY
//                                   .withOpacity(Constant.SIZE_005),
//                               blurRadius: Constant.SIZE_02,
//                             ),
//                           ],
//                         ),
//                         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
//                         child: Column(
//                           children: [
//                             SizedBox(height: Constant.CONTAINER_SIZE_12),
//                             _ProfitLossChart(
//                               months: months,
//                               profitLossData: profitLossData,
//                               maxY: maxY,
//                               selectedIndex: _selectedMonthIndex,
//                               onMonthSelected: (index) {
//                                 setState(() => _selectedMonthIndex = index);
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: Constant.CONTAINER_SIZE_16),
//                       if (selectedProfitLoss == null)
//                         _buildNoDataFoundWidget(context)
//                       else
//                         _buildSelectedMonthDetail(context, selectedData),
//                     ],
//                   ),
//                 );
//               },
//               loading: () => Center(child: ColorLoader3()),
//               error: (_, __) => _buildErrorWidget(context),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSelectionField({
//     required BuildContext context,
//     required String title,
//     required List<String> items,
//     required String? selectedValue,
//     required bool? selectedFilter,
//     required Function(String) onItemSelected,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: Constant.CONTAINER_SIZE_100,
//           height: Constant.CONTAINER_SIZE_48,
//           child: GestureDetector(
//             onTap: () {
//               showSelectionBottomSheet(
//                 context: context,
//                 title: title,
//                 items: items,
//                 selectedFilter: selectedFilter,
//                 selectedValue: selectedValue,
//                 onItemSelected: onItemSelected,
//               );
//             },
//             child: Container(
//               height: Constant.CONTAINER_SIZE_42,
//               padding: EdgeInsets.symmetric(
//                   horizontal: Constant.CONTAINER_SIZE_12,
//                   vertical: Constant.CONTAINER_SIZE_10),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(Constant.SIZE_08),
//                 border: Border.all(
//                   color: Constant.BLACK_SECONDARY,
//                   width: 0.3,
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Text(selectedValue ?? title,
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_14),
//                         textAlign: TextAlign.left,
//                         overflow: TextOverflow.ellipsis),
//                   ),
//                   GestureDetector(
//                     onTap: () {
//                       showSelectionBottomSheet(
//                         context: context,
//                         title: title,
//                         items: items,
//                         selectedFilter: selectedFilter,
//                         selectedValue: selectedValue,
//                         onItemSelected: onItemSelected,
//                       );
//                     },
//                     child: SizedBox(
//                       height: Constant.CONTAINER_SIZE_10,
//                       width: Constant.CONTAINER_SIZE_10,
//                       child: SvgPicture.asset(
//                         ImageAndSvgUtils.ARROW_DOWN_SVG,
//                       ),
//                     ),
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSelectedMonthDetail(BuildContext context, dynamic profitData) {
//     final data = profitData.profitLossData;
//     return Container(
//       decoration: AppStyles.listCardContainerDecoration(context),
//       padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildRow("Fuel Revenue", '₹${data?.totalFuelRevenue ?? 0}'),
//           const DividerWidget(),
//           _buildRow("Non-fuel Revenue", '₹${data?.totalNonFuelRevenue ?? 0}'),
//           const DividerWidget(),
//           _buildRow("Miscellaneous", '₹${data?.miscellaneous ?? 0}'),
//           const DividerWidget(),
//           _buildRow("Dealer Margin", '₹${data?.dealerMargin ?? 0}'),
//           const DividerWidget(),
//           _buildRow("Total Expense", '₹${data?.totalExpense ?? 0}'),
//           const DividerWidget(),
//           _buildRow("Profit/Loss", '₹${data?.profitLoss ?? 0}'),
//         ],
//       ),
//     );
//   }

//   Widget _buildRow(String label, dynamic value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(
//         vertical: Constant.SIZE_04,
//         horizontal: Constant.CONTAINER_SIZE_16,
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(
//               label,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//           const Text(":"),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(
//                 value.toString(),
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorWidget(BuildContext context) {
//     return Center(
//       child: Text(
//         "No profit/loss data available.",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           Constant.FONT_WEIGHT_500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ),
//     );
//   }

//   Widget _buildNoDataFoundWidget(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(top: Constant.CONTAINER_SIZE_20),
//       child: Text(
//         "No data found for selected month.",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_SECONDARY,
//           Constant.FONT_WEIGHT_500,
//           Constant.CONTAINER_SIZE_14,
//         ),
//       ),
//     );
//   }
// }

// // // ─────────────────────────────────────────────────────────────────────────────
// // // ─────────────────────── Chart Widget (Private) ──────────────────────────────
// // // ─────────────────────────────────────────────────────────────────────────────

// class _ProfitLossChart extends StatefulWidget {
//   final List<String> months;
//   final List<double?> profitLossData;
//   final double maxY;
//   final int? selectedIndex;
//   final Function(int) onMonthSelected;

//   _ProfitLossChart({
//     required this.months,
//     required this.profitLossData,
//     required this.maxY,
//     required this.selectedIndex,
//     required this.onMonthSelected,
//   });

//   @override
//   State<_ProfitLossChart> createState() => _ProfitLossChartState();
// }

// class _ProfitLossChartState extends State<_ProfitLossChart> {
//   final ScrollController _scrollController = ScrollController();

//   bool _atEnd = false;

//   void _toggleScroll() {
//     final double scrollAmount = _scrollController.position.maxScrollExtent;
//     _scrollController.animateTo(
//       _atEnd ? 0 : scrollAmount,
//       duration: const Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//     setState(() {
//       _atEnd = !_atEnd;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final barWidth = 40.0;
//     final baseMaxY = widget.maxY <= 0 ? 1 : widget.maxY;

//     final step = (baseMaxY / 6).ceilToDouble();
//     final roundedMaxY = step * 6;

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Rotated Y-axis label
//             Container(
//               height: Constant.CONTAINER_SIZE_200,
//               alignment: Alignment.center,
//               child: RotatedBox(
//                 quarterTurns: 3,
//                 child: Text(
//                   'Amount',
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     Constant.FONT_WEIGHT_400,
//                     Constant.CONTAINER_SIZE_14,
//                   ),
//                 ),
//               ),
//             ),
//             SizedBox(width: Constant.SIZE_05),

//             // Horizontal scrollable chart with arrow icon
//             Expanded(
//               child: Stack(
//                 children: [
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     controller: _scrollController,
//                     child: SizedBox(
//                       width: widget.months.length * barWidth,
//                       height: Constant.CONTAINER_SIZE_200,
//                       child: BarChart(
//                         BarChartData(
//                           alignment: BarChartAlignment.spaceAround,
//                           maxY: roundedMaxY.toDouble(),
//                           minY: 0,
//                           barTouchData: BarTouchData(
//                             enabled: true,
//                             touchTooltipData: BarTouchTooltipData(),
//                             touchCallback: (event, response) {
//                               if (!event.isInterestedForInteractions ||
//                                   response?.spot == null) {
//                                 return;
//                               }
//                               final index =
//                                   response!.spot!.touchedBarGroupIndex;
//                               if (index >= 0 && index < widget.months.length) {
//                                 widget.onMonthSelected(index);
//                               }
//                             },
//                           ),
//                           borderData: FlBorderData(show: false),
//                           gridData: const FlGridData(show: false),
//                           titlesData: FlTitlesData(
//                             leftTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 reservedSize: 40,
//                                 interval: step,
//                                 getTitlesWidget: (value, _) {
//                                   if (value == 0) {
//                                     return Text(
//                                       '0',
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_12,
//                                       ),
//                                     );
//                                   } else {
//                                     String displayValue;
//                                     if (value >= 1000) {
//                                       displayValue =
//                                           '${(value / 1000).toStringAsFixed(0)}k';
//                                     } else {
//                                       displayValue = value.toStringAsFixed(0);
//                                     }

//                                     return Text(
//                                       displayValue,
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_12,
//                                       ),
//                                     );
//                                   }
//                                 },
//                               ),
//                             ),
//                             bottomTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 interval: 1,
//                                 reservedSize:
//                                     28, // 👈 give enough space for month text
//                                 getTitlesWidget: (value, meta) {
//                                   final index = value.toInt();
//                                   if (index < 0 ||
//                                       index >= widget.months.length) {
//                                     return const SizedBox.shrink();
//                                   }

//                                   final shortMonth = widget.months[index];
//                                   final isSelected =
//                                       widget.selectedIndex == index;

//                                   return SideTitleWidget(
//                                     axisSide: meta.axisSide,
//                                     space: 6,
//                                     child: Text(
//                                       shortMonth,
//                                       style: TextStyle(
//                                         fontSize: Constant.CONTAINER_SIZE_12,
//                                         fontWeight: isSelected
//                                             ? Constant.FONT_WEIGHT_500
//                                             : Constant.FONT_WEIGHT_400,
//                                         color: isSelected
//                                             ? Constant.GREEN_PRIMARY
//                                             : Constant.BLACK_PRIMARY,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                             rightTitles: const AxisTitles(
//                                 sideTitles: SideTitles(showTitles: false)),
//                             topTitles: const AxisTitles(
//                                 sideTitles: SideTitles(showTitles: false)),
//                           ),
//                           barGroups: List.generate(
//                             widget.months.length,
//                             (i) {
//                               final value = widget.profitLossData[i];
//                               final isSelected = i == widget.selectedIndex;
//                               final isProfit = (value ?? 0) >= 0;

//                               return BarChartGroupData(
//                                 x: i,
//                                 barsSpace: 4,
//                                 barRods: [
//                                   BarChartRodData(
//                                     toY: value ?? 0,
//                                     width: isSelected ? 14 : 10,
//                                     borderRadius: BorderRadius.circular(4),
//                                     color: isProfit
//                                         ? Constant.GREEN_PRIMARY
//                                         : Constant.RED_PRIMARY,
//                                     rodStackItems: isSelected
//                                         ? [
//                                             BarChartRodStackItem(
//                                               0,
//                                               value ?? 0,
//                                               Colors.black.withOpacity(
//                                                   0.1), // light highlight underlay
//                                             ),
//                                           ]
//                                         : [],
//                                   ),
//                                 ],
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     right: 0,
//                     top: 0,
//                     bottom: 0,
//                     child: GestureDetector(
//                       onTap: _toggleScroll,
//                       child: _atEnd
//                           ? const ShimmerArrows(
//                               spacing: 1,
//                               direction: ShimmerArrowDirection.backward)
//                           : const ShimmerArrows(
//                               spacing: 1,
//                               direction: ShimmerArrowDirection.forward),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         SizedBox(
//           height: Constant.CONTAINER_SIZE_30,
//           child: Center(
//             child: Text(
//               'Months',
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';

class ProfitAndLossReportsScreen extends ConsumerStatefulWidget {
  const ProfitAndLossReportsScreen({super.key});

  @override
  ConsumerState<ProfitAndLossReportsScreen> createState() =>
      _ProfitAndLossReportsScreenState();
}

class _ProfitAndLossReportsScreenState
    extends ConsumerState<ProfitAndLossReportsScreen> {
  int? _selectedMonthIndex;

  // ✅ Default to current year dynamically
  String? selectedYear = DateTime.now().year.toString();

  int loginUserId = 0;
  int petrolPumpId = 0;
  String? selectedMonth;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    int currentMonthIndex = DateTime.now().month - 1;
    selectedMonth = ListUtil.monthList[currentMonthIndex];
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'year': selectedYear ?? DateTime.now().year.toString(),
      'month': selectedMonth ?? "",
      'partUrl': NetworkUrl.dboardProfitAndLossUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardProfitAndLossProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Constant.CONTAINER_SIZE_20),
                topRight: Radius.circular(Constant.CONTAINER_SIZE_20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
                  blurRadius: Constant.SIZE_02,
                ),
              ],
            ),
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildSelectionField(
                      context: context,
                      title: "Year",
                      items: ListUtil.yearList,
                      selectedValue: selectedYear,
                      selectedFilter: selectedYear != null,
                      onItemSelected: (value) => setState(() {
                        selectedYear = value;
                      }),
                    ),
                    SizedBox(width: Constant.SIZE_10),
                    _buildSelectionField(
                      context: context,
                      title: "Month",
                      items: ["All", ...ListUtil.monthList],
                      selectedValue: selectedMonth,
                      selectedFilter: selectedMonth != null,
                      onItemSelected: (value) => setState(() {
                        selectedMonth = value;
                      }),
                    ),
                  ],
                ),
                Row(
                  children: [
                    TextButton.icon(
                      iconAlignment: IconAlignment.start,
                      onPressed: () {},
                      label: Text("Profit",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_12)),
                      icon: const Icon(Icons.circle,
                          size: 12, color: Constant.GREEN_PRIMARY),
                    ),
                    TextButton.icon(
                      iconAlignment: IconAlignment.start,
                      onPressed: () {},
                      label: Text("Loss",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_12)),
                      icon: const Icon(Icons.circle,
                          size: 12, color: Constant.RED_PRIMARY),
                    ),
                  ],
                ),
              ],
            ),
          ),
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

                final months = fullDataList.map((e) {
                  final monthYear = e.monthYear ?? '';
                  if (monthYear.contains('-')) {
                    return monthYear.split('-')[0].substring(0, 3);
                  }
                  return monthYear.substring(0, 3);
                }).toList();

                final profitLossData = fullDataList
                    .map((e) => e.profitLossData?.profitLoss)
                    .toList();

                final validValues =
                    profitLossData.whereType<double>().toList();
                final maxY = validValues.isEmpty
                    ? 10.0
                    : validValues.reduce((a, b) => a > b ? a : b);

                final selectedData = fullDataList[_selectedMonthIndex!];
                final selectedProfitLoss = selectedData.profitLossData;

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Constant.WHITE_PRIMARY,
                          borderRadius: BorderRadius.only(
                            bottomLeft:
                                Radius.circular(Constant.CONTAINER_SIZE_20),
                            bottomRight:
                                Radius.circular(Constant.CONTAINER_SIZE_20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Constant.WHITE_PRIMARY
                                  .withOpacity(Constant.SIZE_005),
                              blurRadius: Constant.SIZE_02,
                            ),
                          ],
                        ),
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
        SizedBox(
          width: Constant.CONTAINER_SIZE_100,
          height: Constant.CONTAINER_SIZE_48,
          child: GestureDetector(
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
              height: Constant.CONTAINER_SIZE_42,
              padding: EdgeInsets.symmetric(
                  horizontal: Constant.CONTAINER_SIZE_12,
                  vertical: Constant.CONTAINER_SIZE_10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Constant.SIZE_08),
                border: Border.all(color: Constant.BLACK_SECONDARY, width: 0.3),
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
                    child: SizedBox(
                      height: Constant.CONTAINER_SIZE_10,
                      width: Constant.CONTAINER_SIZE_10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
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
          horizontal: Constant.CONTAINER_SIZE_16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(value.toString(),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text("No profit/loss data available.",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
    );
  }

  Widget _buildNoDataFoundWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: Constant.CONTAINER_SIZE_20),
      child: Text("No data found for selected month.",
          style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chart Widget (Private)
// ─────────────────────────────────────────────────────────────────────────────

class _ProfitLossChart extends StatefulWidget {
  final List<String> months;
  final List<double?> profitLossData;
  final double maxY;
  final int? selectedIndex;
  final Function(int) onMonthSelected;

  _ProfitLossChart({
    required this.months,
    required this.profitLossData,
    required this.maxY,
    required this.selectedIndex,
    required this.onMonthSelected,
  });

  @override
  State<_ProfitLossChart> createState() => _ProfitLossChartState();
}

class _ProfitLossChartState extends State<_ProfitLossChart> {
  final ScrollController _scrollController = ScrollController();
  bool _atEnd = false;

  void _toggleScroll() {
    final double scrollAmount = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      _atEnd ? 0 : scrollAmount,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    setState(() => _atEnd = !_atEnd);
  }

  @override
  Widget build(BuildContext context) {
    final barWidth = 40.0;
    final baseMaxY = widget.maxY <= 0 ? 1 : widget.maxY;
    final step = (baseMaxY / 6).ceilToDouble();
    final roundedMaxY = step * 6;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: Constant.CONTAINER_SIZE_200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text('Amount',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14)),
              ),
            ),
            SizedBox(width: Constant.SIZE_05),
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    child: SizedBox(
                      width: widget.months.length * barWidth,
                      height: Constant.CONTAINER_SIZE_200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: roundedMaxY.toDouble(),
                          minY: 0,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(),
                            touchCallback: (event, response) {
                              if (!event.isInterestedForInteractions ||
                                  response?.spot == null) return;
                              final index =
                                  response!.spot!.touchedBarGroupIndex;
                              if (index >= 0 && index < widget.months.length) {
                                widget.onMonthSelected(index);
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
                                interval: step,
                                getTitlesWidget: (value, _) {
                                  if (value == 0) {
                                    return Text('0',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_12));
                                  }
                                  final displayValue = value >= 1000
                                      ? '${(value / 1000).toStringAsFixed(0)}k'
                                      : value.toStringAsFixed(0);
                                  return Text(displayValue,
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_12));
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 ||
                                      index >= widget.months.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final shortMonth = widget.months[index];
                                  final isSelected =
                                      widget.selectedIndex == index;
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 6,
                                    child: Text(shortMonth,
                                        style: TextStyle(
                                          fontSize: Constant.CONTAINER_SIZE_12,
                                          fontWeight: isSelected
                                              ? Constant.FONT_WEIGHT_500
                                              : Constant.FONT_WEIGHT_400,
                                          color: isSelected
                                              ? Constant.GREEN_PRIMARY
                                              : Constant.BLACK_PRIMARY,
                                        )),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: List.generate(widget.months.length, (i) {
                            final value = widget.profitLossData[i];
                            final isSelected = i == widget.selectedIndex;
                            final isProfit = (value ?? 0) >= 0;
                            return BarChartGroupData(
                              x: i,
                              barsSpace: 4,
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
                                          BarChartRodStackItem(0, value ?? 0,
                                              Colors.black.withOpacity(0.1)),
                                        ]
                                      : [],
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _toggleScroll,
                      child: _atEnd
                          ? const ShimmerArrows(
                              spacing: 1,
                              direction: ShimmerArrowDirection.backward)
                          : const ShimmerArrows(
                              spacing: 1,
                              direction: ShimmerArrowDirection.forward),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(
          height: Constant.CONTAINER_SIZE_30,
          child: Center(
            child: Text('Months',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14)),
          ),
        ),
      ],
    );
  }
}