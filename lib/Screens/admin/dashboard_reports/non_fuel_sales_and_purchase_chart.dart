import 'dart:math' as math;
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BarChartScreen extends StatelessWidget {
  final List<double> salesData;
  final List<double> purchaseData;
  final List<String> months;
  final List<String> fuelTypes;
  final double maxY;
  final bool isFuelTab; // true for fuel, false for product

  const BarChartScreen({
    Key? key,
    required this.salesData,
    required this.purchaseData,
    required this.months,
    required this.fuelTypes,
    required this.maxY,
    required this.isFuelTab,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const groupWidth = 40.0;
    final chartWidth = months.length * groupWidth;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: Constant.CONTAINER_SIZE_200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  isFuelTab ? 'Kilo Litre' : "Quantity",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: chartWidth,
                  height: 220,
                  child: Stack(
                    children: [
                      // Positioned.fill(
                      //   child: CustomPaint(
                      //     painter: MonthGroupBackground(
                      //       totalBars: months.length,
                      //       itemsPerMonth: isFuelTab ? 4 : 1,
                      //       highlightColor: Constant.GREEN_SECONDARY,
                      //     ),
                      //   ),
                      // ),
                      BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          groupsSpace: 20,
                          maxY: maxY == 0 ? 10 : maxY * 1.2,
                          barTouchData: BarTouchData(enabled: false),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, _) => Text(
                                  value.toInt().toString(),
                                  style: TextStyle(fontSize: Constant.SIZE_10),
                                ),
                                interval: maxY == 0 ? 1 : maxY / 4,
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, _) {
                                  final index = value.toInt();
                                  if (index >= months.length) {
                                    return const SizedBox();
                                  }

                                  final currentMonth = months[index];
                                  final label = fuelTypes[index];

                                  final itemsPerMonth = isFuelTab ? 4 : 1;
                                  final monthIndex = index ~/ itemsPerMonth;
                                  final middleIndex =
                                      (monthIndex * itemsPerMonth) +
                                          (itemsPerMonth ~/ 2);

                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          label,
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      if (index == middleIndex)
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            currentMonth.substring(0, 3),
                                            style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_500,
                                              Constant.CONTAINER_SIZE_16,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          barGroups: List.generate(months.length, (i) {
                            final salesValue =
                                (i < salesData.length && salesData[i] > 0)
                                    ? salesData[i]
                                    : 0.1;
                            final purchaseValue =
                                (i < purchaseData.length && purchaseData[i] > 0)
                                    ? purchaseData[i]
                                    : 0.1;

                            final cappedSales = math.min(salesValue, maxY);
                            final cappedPurchase =
                                math.min(purchaseValue, maxY);

                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: cappedSales,
                                  color: Constant.GREEN_PRIMARY,
                                  width: Constant.SIZE_08,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                BarChartRodData(
                                  toY: cappedPurchase,
                                  color: Constant.RED_PRIMARY,
                                  width: Constant.SIZE_08,
                                  borderRadius:
                                      BorderRadius.circular(Constant.SIZE_04),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Text(
          'Months',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ],
    );
  }
}

class MonthGroupBackground extends CustomPainter {
  final int totalBars;
  final int itemsPerMonth;
  final Color highlightColor;
  final double leftPadding;

  MonthGroupBackground({
    required this.totalBars,
    this.itemsPerMonth = 4,
    this.highlightColor = Constant.GREEN_SECONDARY,
    this.leftPadding = 28, // should match leftTitles reservedSize
  });

  @override
  void paint(Canvas canvas, Size size) {
    // each bar slot width (without subtracting leftPadding)
    final singleBarWidth = size.width / totalBars;

    // total group width (all fuels for a month)
    final groupWidth = itemsPerMonth * singleBarWidth;

    for (int i = 0; i < totalBars; i += itemsPerMonth) {
      final monthIndex = i ~/ itemsPerMonth;

      if (monthIndex % 2 == 0) {
        final left = i * singleBarWidth;
        final right = left + groupWidth;

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTRB(left, 0, right, size.height),
          const Radius.circular(12),
        );

        final paint = Paint()..color = highlightColor.withOpacity(0.2);
        canvas.drawRRect(rect, paint);
      }
    }
  }

  // @override
  // void paint(Canvas canvas, Size size) {
  //   // width for one bar
  //   final singleBarWidth = (size.width - leftPadding) / totalBars;

  //   // width for one month group
  //   final groupWidth = itemsPerMonth * singleBarWidth;

  //   for (int i = 0; i < totalBars; i += itemsPerMonth) {
  //     final monthIndex = i ~/ itemsPerMonth;

  //     if (monthIndex % 2 == 0) {
  //       final left = leftPadding + i * singleBarWidth;
  //       final right = left + groupWidth;

  //       final rect = RRect.fromRectAndRadius(
  //         Rect.fromLTRB(left, 0, right, size.height),
  //         const Radius.circular(12),
  //       );

  //       final paint = Paint()..color = highlightColor.withOpacity(0.2);
  //       canvas.drawRRect(rect, paint);
  //     }
  //   }
  // }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// class MonthGroupBackground extends CustomPainter {
//   final int totalBars;
//   final int itemsPerMonth;
//   final Color highlightColor;
//   final double leftPadding;

//   MonthGroupBackground({
//     required this.totalBars,
//     this.itemsPerMonth = 4,
//     this.highlightColor = Constant.GREEN_SECONDARY,
//     this.leftPadding = 28, // should match leftTitles reservedSize
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     // ✅ now barWidth is based on available width excluding left padding
//     final barWidth = (size.width - leftPadding) / totalBars;

//     for (int i = 0; i < totalBars; i += itemsPerMonth) {
//       final monthIndex = i ~/ itemsPerMonth;

//       if (monthIndex % 2 == 0) {
//         final left = leftPadding + i * barWidth; // shifted by leftPadding
//         final right = leftPadding + (i + itemsPerMonth) * barWidth;

//         final rect = RRect.fromRectAndRadius(
//           Rect.fromLTRB(left, 0, right, size.height),
//           const Radius.circular(12),
//         );

//         final paint = Paint()..color = highlightColor;
//         canvas.drawRRect(rect, paint);
//       }
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
