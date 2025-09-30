import 'package:efuelsoft/common/app_imports.dart';

class NonFuelSaleChart extends ConsumerStatefulWidget {
  final List<String> months;
  final List<double?> profitLossData;
  final double maxY;
  final int? selectedIndex;
  final String? selectedMonth;
  final Function(int) onMonthSelected;

  const NonFuelSaleChart({
    super.key,
    required this.months,
    required this.profitLossData,
    required this.maxY,
    required this.selectedIndex,
    required this.onMonthSelected,
    required this.selectedMonth,
  });

  @override
  ConsumerState<NonFuelSaleChart> createState() => _NonFuelSaleChartState();
}

class _NonFuelSaleChartState extends ConsumerState<NonFuelSaleChart> {
  final ScrollController _scrollController = ScrollController();

  bool _atEnd = false;

  void _toggleScroll() {
    final double scrollAmount = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      _atEnd ? 0 : scrollAmount,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    setState(() {
      _atEnd = !_atEnd;
    });
  }

  @override
  Widget build(BuildContext context) {
    const barWidth = 40.0;
    final baseMaxY = widget.maxY == 0 ? 10000 : widget.maxY;
    final roundedMaxY = ((baseMaxY / 30000).ceil()) * 30000;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rotated Y-axis label
            Container(
              height: Constant.CONTAINER_SIZE_200,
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
            SizedBox(width: Constant.SIZE_05),

            // Horizontal scrollable chart with arrow icon
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    child: Container(
                      width: widget.months.length * barWidth,
                      height: Constant.CONTAINER_SIZE_220,
                      padding: const EdgeInsets.only(top: 8, left: 8),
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
                                  response?.spot == null) {
                                return;
                              }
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
                                interval: 20,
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
                                reservedSize: 30,
                                getTitlesWidget: (value, _) {
                                  final index = value.toInt();
                                  if (index >= widget.months.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final isSelected =
                                      widget.selectedIndex == index;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      widget.months[index].substring(0, 3),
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
                            widget.months.length,
                            (i) {
                              final value = widget.profitLossData[i];
                              final isSelected = i == widget.selectedIndex;
                              final isProfit = (value ?? 0) >= 0;

                              return BarChartGroupData(
                                x: i,
                                barsSpace: 10,
                                barRods: [
                                  BarChartRodData(
                                    toY: (value ?? 0) > widget.maxY
                                        ? widget.maxY
                                        : (value ?? 0),
                                    width: isSelected ? 14 : 10,
                                    borderRadius: BorderRadius.circular(4),
                                    color: isProfit
                                        ? Constant.GREEN_PRIMARY
                                        : Constant.RED_PRIMARY,
                                    rodStackItems: isSelected
                                        ? [
                                            BarChartRodStackItem(
                                              0,
                                              (value ?? 0) > widget.maxY
                                                  ? widget.maxY
                                                  : (value ?? 0),
                                              Colors.black.withOpacity(0.1),
                                            ),
                                          ]
                                        : [],
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: (widget.selectedMonth == "all")
                        ? GestureDetector(
                            onTap: _toggleScroll,
                            child: _atEnd
                                ? const ShimmerArrows(
                                    spacing: 1,
                                    direction: ShimmerArrowDirection.backward,
                                  )
                                : const ShimmerArrows(
                                    spacing: 1,
                                    direction: ShimmerArrowDirection.forward,
                                  ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(
          height: Constant.CONTAINER_SIZE_30,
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
