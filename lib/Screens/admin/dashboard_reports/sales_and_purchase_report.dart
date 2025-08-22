import 'dart:math' as math;

import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_non_fuel_model.dart';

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

  String? selectedYear = "2025";

  String selectedFuelType = "";
  String selectedProductType = "";

  int loginUserId = 0;
  int petrolPumpId = 0;

  bool isInitialized = false;
  String? selectedMonth;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    // Add "All" option + set default as current month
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
    });
  }

  String getDashboardParams({
    required StockTab tab,
    required int petrolPumpId,
  }) {
    return jsonEncode({
      'year': selectedYear,
      'petrolPumpId': petrolPumpId,
      'partUrl': tab == StockTab.fuel
          ? NetworkUrl.dboardSalesAndPurchaseFuelUrl
          : NetworkUrl.dboardSalesAndPurchaseNonFuelUrl,
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = getDashboardParams(
      tab: selectedStockTab,
      petrolPumpId: petrolPumpId,
    );

    final provider = selectedStockTab == StockTab.fuel
        ? dashboardSalesAndPurchaseFuelProvider
        : dashboardSalesAndPurchaseNonFuelProvider;

    final salesAndPurchaseAsyncValue = ref.watch(provider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: salesAndPurchaseAsyncValue.when(
              data: (data) {
                // if (!isInitialized && selectedStockTab == StockTab.fuel) {
                //   final model = _getTypedModel(data);
                //   if ((model.monthlyData?.isNotEmpty ?? false) &&
                //       selectedFuelType.isEmpty) {
                //     final firstFuelType =
                //         model.monthlyData?.first.fuelType ?? '';
                //     WidgetsBinding.instance.addPostFrameCallback((_) {
                //       if (mounted) {
                //         setState(() {
                //           selectedFuelType = firstFuelType;
                //           isInitialized = true;
                //         });
                //       }
                //     });
                //   }
                // }

                return SingleChildScrollView(
                    child: buildMainContainer(context, data));
              },
              loading: () => Center(child: ColorLoader3()),
              error: (_, __) => _buildErrorWidget(context),
            ),
          ),
        ],
      ),
    );
  }

  dynamic _getTypedModel(dynamic data) {
    return selectedStockTab == StockTab.fuel
        ? data as SalesAndPurchaseFuelModel
        : data as SalesAndPurchaseNonFuelModel;
  }

  Widget buildMainContainer(BuildContext context, dynamic data) {
    final model = _getTypedModel(data);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.SIZE_10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Constant.SIZE_10),
              _buildTabHeader(context),
              SizedBox(height: Constant.SIZE_10),
              _buildFilterRow(context),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildFuelChartAndList(context, model),
            ],
          ),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        buildTotalQuantity(context, data),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.SIZE_10),
          child: Column(
            children: [
              SizedBox(
                height: 32,
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          int currentMonthIndex = DateTime.now().month - 1;
                          setState(() {
                            selectedMonth =
                                ListUtil.monthList[currentMonthIndex];
                            selectedSalesTab = SalesTab.sales;
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: selectedSalesTab == SalesTab.sales
                              ? Constant.GREEN_PRIMARY
                              : Constant.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_50),
                          ),
                        ),
                        child: Text(
                          'Sales',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedSalesTab == SalesTab.sales
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          int currentMonthIndex = DateTime.now().month - 1;
                          setState(() {
                            selectedMonth =
                                ListUtil.monthList[currentMonthIndex];
                            selectedSalesTab = SalesTab.purchase;
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: selectedSalesTab == SalesTab.purchase
                              ? Constant.GREEN_PRIMARY
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_50),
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
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              buildFilterTransaction(context, data),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildFilterTransaction(BuildContext context, dynamic data) {
    final model = _getTypedModel(data);
    List<dynamic> filteredMonthly;

    if (selectedStockTab == StockTab.fuel) {
      final String selectedType = selectedFuelType.trim().toLowerCase();
      filteredMonthly = data.monthlyData?.where((e) {
            final typeMatch = selectedType.isEmpty ||
                (e.fuelType ?? '').toLowerCase().trim() == selectedType;
            final monthMatch =
                selectedMonth == null || e.month == selectedMonth;
            return typeMatch && monthMatch;
          }).toList() ??
          [];
    } else {
      final String selectedType = selectedProductType.trim().toLowerCase();
      filteredMonthly = data.monthlyData?.where((e) {
            final typeMatch = selectedType.isEmpty ||
                (e.productType ?? '').toLowerCase().trim() == selectedType;
            final monthMatch =
                selectedMonth == null || e.month == selectedMonth;
            return typeMatch && monthMatch;
          }).toList() ??
          [];
    }

    final salesData = <double>[];
    final purchaseData = <double>[];
    final months = <String>[];

    for (var entry in filteredMonthly) {
      months.add(entry.month ?? '');
      salesData.add(entry.salesKl ?? 0.0);
      purchaseData.add(entry.purchaseKl ?? 0.0);
    }

    final filteredList = model.dailyTransactions
            ?.where((tx) {
              String fuelType = '';
              String productType = '';

              if (selectedStockTab == StockTab.fuel) {
                fuelType = tx.fuelType?.toLowerCase().trim() ?? '';
              } else {
                productType = tx.productType?.toLowerCase().trim() ?? '';
              }

              final type = tx.type?.toLowerCase() ?? '';

              final matchesType = selectedStockTab == StockTab.fuel
                  ? selectedFuelType.trim().isEmpty ||
                      fuelType == selectedFuelType.toLowerCase().trim()
                  : selectedProductType.trim().isEmpty ||
                      productType == selectedProductType.toLowerCase().trim();

              final matchesMonth = selectedMonth == null ||
                  (tx.date != null &&
                      _extractMonthName(tx.date!) == selectedMonth);

              final isCorrectTab = selectedSalesTab == SalesTab.sales
                  ? ['sale', 'sales'].contains(type)
                  : type == 'purchase';

              return isCorrectTab && matchesType && matchesMonth;
            })
            .map((e) => {
                  "date": e.date ?? '',
                  "amount": "${e.quantityKl ?? 0.0} KL",
                })
            .toList() ??
        [];

    return _buildTransactionList(context, filteredList);
  }

  String _extractMonthName(String dateString) {
    try {
      final parts = dateString.split('/');
      if (parts.length != 3) return '';
      final month = int.parse(parts[1]);
      return ListUtil.monthList[month - 1];
    } catch (_) {
      return '';
    }
  }

  Widget buildTotalQuantity(BuildContext context, dynamic data) {
    final model = _getTypedModel(data);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              border: Border.all(color: Constant.GREEN_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: Constant.GREEN_PRIMARY,
                      size: Constant.CONTAINER_SIZE_12,
                    ),
                    SizedBox(width: Constant.SIZE_04),
                    Text("Sales",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_12)),
                  ],
                ),
                SizedBox(height: Constant.SIZE_08),
                Row(
                  children: [
                    SvgPicture.asset(
                      ImageAndSvgUtils.FUEL_DROP_SVG,
                      color: Constant.GREEN_PRIMARY,
                    ),
                    SizedBox(width: Constant.SIZE_05),
                    Text(
                      "${model.totalSalesKl.toString()} KL",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_12),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              border: Border.all(color: Constant.RED_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        color: Constant.RED_PRIMARY,
                        size: Constant.CONTAINER_SIZE_12),
                    SizedBox(width: Constant.SIZE_05),
                    Text(
                      "Purchase",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.RED_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_12),
                    ),
                  ],
                ),
                SizedBox(height: Constant.SIZE_08),
                Row(
                  children: [
                    SvgPicture.asset(
                      ImageAndSvgUtils.FUEL_DROP_SVG,
                      color: Constant.RED_PRIMARY,
                    ),
                    SizedBox(width: Constant.SIZE_05),
                    Text(
                      "${model.totalPurchaseKl.toString()} KL",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.RED_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabHeader(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Row(
        children: StockTab.values.map((tab) {
          final isSelected = selectedStockTab == tab;
          return Expanded(
            child: TextButton(
              onPressed: () {
                setState(() => selectedStockTab = tab);
              },
              style: TextButton.styleFrom(
                backgroundColor:
                    isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                ),
              ),
              child: Text(
                tab == StockTab.fuel ? 'Fuel' : 'Non-Fuel',
                style: AppStyles.customTextStyle(
                  context,
                  isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        selectedStockTab == StockTab.fuel
            ? Expanded(
                child: buildDropdownField(
                  context,
                  label: "Fuel Type",
                  selectedValue: selectedFuelType,
                  selecedType: "fuel_type",
                  errorText: null,
                  onSelected: (val) => setState(() => selectedFuelType = val),
                ),
              )
            : Expanded(
                child: buildDropdownField(
                  context,
                  label: "Product Category",
                  selectedValue: selectedProductType,
                  selecedType: "product_category",
                  errorText: null,
                  onSelected: (val) =>
                      setState(() => selectedProductType = val),
                ),
              ),
        SizedBox(width: Constant.SIZE_08),
        Expanded(
          child: _buildSelectionField(
            context: context,
            title: "Month",
            items: ["All", ...ListUtil.monthList],
            selectedValue: selectedMonth,
            selectedFilter: selectedMonth != null,
            onItemSelected: (value) => setState(() {
              selectedMonth = value;
            }),
          ),
        ),
        SizedBox(width: Constant.SIZE_08),
        Expanded(
          child: _buildSelectionField(
            context: context,
            title: "Year",
            items: ListUtil.yearList,
            selectedValue: selectedYear,
            selectedFilter: selectedYear != null,
            onItemSelected: (value) => setState(() {
              selectedYear = value;
            }),
          ),
        ),
      ],
    );
  }

//   Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
//   List<dynamic> filteredMonthly;

//   if (selectedStockTab == StockTab.fuel) {
//     final String selectedType = selectedFuelType.trim().toLowerCase();

//     // If "All" fuel types selected → take everything
//     filteredMonthly = data.monthlyData?.where((e) {
//           final bool monthMatch =
//               selectedMonth == 'All' || e.month == selectedMonth;
//           return monthMatch;
//         }).toList() ??
//         [];

//     // Group by month (sum sales & purchases across fuel types)
//     if (selectedType.isEmpty || selectedType == "all") {
//       final Map<String, Map<String, double>> grouped = {};
//       for (var entry in filteredMonthly) {
//         final month = entry.month ?? "Unknown";
//         grouped.putIfAbsent(month, () => {"sales": 0.0, "purchase": 0.0});
//         grouped[month]!["sales"] =
//             (grouped[month]!["sales"] ?? 0) + (entry.salesKl ?? 0.0);
//         grouped[month]!["purchase"] =
//             (grouped[month]!["purchase"] ?? 0) + (entry.purchaseKl ?? 0.0);
//       }

//       filteredMonthly = grouped.entries.map((e) {
//         return {
//           "month": e.key,
//           "salesKl": e.value["sales"],
//           "purchaseKl": e.value["purchase"],
//         };
//       }).toList();
//     } else {
//       // If specific fuel type is selected
//       filteredMonthly = filteredMonthly.where((e) {
//         final fuelType = (e.fuelType ?? '').toLowerCase().trim();
//         return fuelType == selectedType;
//       }).toList();
//     }
//   } else {
//     // Non-fuel stock logic (unchanged)
//     final String selectedType = selectedProductType.toLowerCase().trim();
//     filteredMonthly = data.monthlyData?.where((e) {
//           final typeMatch =
//               (e.productType ?? '').toLowerCase().trim() == selectedType;
//           final monthMatch = selectedMonth == null || e.month == selectedMonth;
//           return typeMatch && monthMatch;
//         }).toList() ??
//         [];
//   }

//   final salesData = <double>[];
//   final purchaseData = <double>[];
//   final months = <String>[];

//   for (var entry in filteredMonthly) {
//     months.add(entry["month"] ?? entry.month ?? '');
//     salesData.add(entry["salesKl"] ?? entry.salesKl ?? 0.0);
//     purchaseData.add(entry["purchaseKl"] ?? entry.purchaseKl ?? 0.0);
//   }

//   // Calculate max Y axis
//   final rawMaxY = [
//     ...salesData,
//     ...purchaseData,
//   ].fold<double>(0.0, (max, value) => value > max ? value : max);
//   final roundedMaxY = (rawMaxY / 20).ceil() * 20;
//   final maxY = roundedMaxY > 100 ? 100.0 : roundedMaxY.toDouble();

//   return Column(
//     children: [
//       _buildBarChart(context, salesData, purchaseData, months, maxY),
//     ],
//   );
// }

//   Widget _buildBarChart(
//     BuildContext context,
//     List<double> salesData,
//     List<double> purchaseData,
//     List<String> months,
//     double maxY,
//   ) {
//     return AspectRatio(
//       aspectRatio: 1.7,
//       child: BarChart(
//         BarChartData(
//           alignment: BarChartAlignment.start,
//           groupsSpace: 20,
//           maxY: maxY == 0 ? 10 : maxY * 1.2,
//           barTouchData: BarTouchData(enabled: false),
//           borderData: FlBorderData(show: false),
//           gridData: const FlGridData(show: false),
//           titlesData: FlTitlesData(
//             leftTitles: AxisTitles(
//               sideTitles: SideTitles(
//                 showTitles: true,
//                 reservedSize: 28,
//                 getTitlesWidget: (value, _) => Text(
//                   value.toInt().toString(),
//                   style: TextStyle(fontSize: Constant.SIZE_10),
//                 ),
//                 interval: maxY == 0 ? 1 : maxY / 4,
//               ),
//             ),
//             bottomTitles: AxisTitles(
//               sideTitles: SideTitles(
//                 showTitles: true,
//                 getTitlesWidget: (value, _) {
//                   final index = value.toInt();
//                   if (index >= months.length) return const SizedBox();
//                   return Padding(
//                     padding: EdgeInsets.only(top: Constant.SIZE_04),
//                     child: Text(
//                       months[index].substring(0, 3),
//                       style: TextStyle(fontSize: Constant.CONTAINER_SIZE_12),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             rightTitles: const AxisTitles(
//               sideTitles: SideTitles(showTitles: false),
//             ),
//             topTitles: const AxisTitles(
//               sideTitles: SideTitles(showTitles: false),
//             ),
//           ),
//           barGroups: List.generate(months.length, (i) {
//             final salesValue =
//                 (i < salesData.length && salesData[i] > 0) ? salesData[i] : 0.1;
//             final purchaseValue =
//                 (i < purchaseData.length && purchaseData[i] > 0)
//                     ? purchaseData[i]
//                     : 0.1;

//             // Cap values so they don't exceed maxY
//             final cappedSales = math.min(salesValue, maxY);
//             final cappedPurchase = math.min(purchaseValue, maxY);

//             return BarChartGroupData(x: i, barRods: [
//               BarChartRodData(
//                 toY: cappedSales,
//                 color: Constant.GREEN_PRIMARY,
//                 width: Constant.SIZE_08,
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               BarChartRodData(
//                 toY: cappedPurchase,
//                 color: Constant.RED_PRIMARY,
//                 width: Constant.SIZE_08,
//                 borderRadius: BorderRadius.circular(Constant.SIZE_04),
//               ),
//             ]);
//           }),
//         ),
//       ),
//     );
//   }

  // Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
  //   List<dynamic> filteredMonthly;

  //   if (selectedStockTab == StockTab.fuel) {
  //     final String selectedType = selectedFuelType.trim().toLowerCase();

  //     filteredMonthly = data.monthlyData?.where((e) {
  //           final bool monthMatch =
  //               selectedMonth == 'All' || e.month == selectedMonth;
  //           return monthMatch;
  //         }).toList() ??
  //         [];

  //     // If "All" → don’t merge, just keep all fuel types
  //     if (!(selectedType.isEmpty || selectedType == "all")) {
  //       filteredMonthly = filteredMonthly.where((e) {
  //         final fuelType = (e.fuelType ?? '').toLowerCase().trim();
  //         return fuelType == selectedType;
  //       }).toList();
  //     }
  //   } else {
  //     // Non-fuel stock
  //     final String selectedType = selectedProductType.toLowerCase().trim();
  //     filteredMonthly = data.monthlyData?.where((e) {
  //           final typeMatch =
  //               (e.productType ?? '').toLowerCase().trim() == selectedType;
  //           final monthMatch =
  //               selectedMonth == null || e.month == selectedMonth;
  //           return typeMatch && monthMatch;
  //         }).toList() ??
  //         [];
  //   }

  //   final salesData = <double>[];
  //   final purchaseData = <double>[];
  //   final months = <String>[];

  //   for (var entry in filteredMonthly) {
  //     months.add(entry.month ?? ''); // keep duplicates for chart grouping
  //     salesData.add(entry.salesKl ?? 0.0);
  //     purchaseData.add(entry.purchaseKl ?? 0.0);
  //   }

  //   // Compute Y axis max
  //   final rawMaxY = [
  //     ...salesData,
  //     ...purchaseData,
  //   ].fold<double>(0.0, (max, value) => value > max ? value : max);
  //   final roundedMaxY = (rawMaxY / 20).ceil() * 20;
  //   final maxY = roundedMaxY > 100 ? 100.0 : roundedMaxY.toDouble();

  //   return Column(
  //     children: [
  //       _buildBarChart(context, salesData, purchaseData, months, maxY),
  //     ],
  //   );
  // }

  // Widget _buildBarChart(
  //   BuildContext context,
  //   List<double> salesData,
  //   List<double> purchaseData,
  //   List<String> months,
  //   double maxY,
  // ) {
  //   return AspectRatio(
  //     aspectRatio: 1.7,
  //     child: BarChart(
  //       BarChartData(
  //         alignment: BarChartAlignment.start,
  //         groupsSpace: 20,
  //         maxY: maxY == 0 ? 10 : maxY * 1.2,
  //         barTouchData: BarTouchData(enabled: false),
  //         borderData: FlBorderData(show: false),
  //         gridData: const FlGridData(show: false),
  //         titlesData: FlTitlesData(
  //           leftTitles: AxisTitles(
  //             sideTitles: SideTitles(
  //               showTitles: true,
  //               reservedSize: 28,
  //               getTitlesWidget: (value, _) => Text(
  //                 value.toInt().toString(),
  //                 style: TextStyle(fontSize: Constant.SIZE_10),
  //               ),
  //               interval: maxY == 0 ? 1 : maxY / 4,
  //             ),
  //           ),
  //           bottomTitles: AxisTitles(
  //             sideTitles: SideTitles(
  //               showTitles: true,
  //               getTitlesWidget: (value, _) {
  //                 final index = value.toInt();
  //                 if (index >= months.length) return const SizedBox();

  //                 final currentMonth = months[index];

  //                 // Find the first & last index of this month
  //                 final firstIndex = months.indexOf(currentMonth);
  //                 final lastIndex = months.lastIndexOf(currentMonth);

  //                 // Compute middle index
  //                 final middleIndex = ((firstIndex + lastIndex) / 2).round();

  //                 // Show month only in the middle
  //                 if (index != middleIndex) {
  //                   return const SizedBox();
  //                 }

  //                 return Padding(
  //                   padding: EdgeInsets.only(top: Constant.SIZE_04),
  //                   child: Text(
  //                     currentMonth.substring(0, 3),
  //                     style: TextStyle(fontSize: Constant.CONTAINER_SIZE_12),
  //                   ),
  //                 );
  //               },
  //             ),
  //           ),
  //           rightTitles: const AxisTitles(
  //             sideTitles: SideTitles(showTitles: false),
  //           ),
  //           topTitles: const AxisTitles(
  //             sideTitles: SideTitles(showTitles: false),
  //           ),
  //         ),
  //         barGroups: List.generate(months.length, (i) {
  //           final salesValue =
  //               (i < salesData.length && salesData[i] > 0) ? salesData[i] : 0.1;
  //           final purchaseValue =
  //               (i < purchaseData.length && purchaseData[i] > 0)
  //                   ? purchaseData[i]
  //                   : 0.1;

  //           final cappedSales = math.min(salesValue, maxY);
  //           final cappedPurchase = math.min(purchaseValue, maxY);

  //           return BarChartGroupData(x: i, barRods: [
  //             BarChartRodData(
  //               toY: cappedSales,
  //               color: Constant.GREEN_PRIMARY,
  //               width: Constant.SIZE_08,
  //               borderRadius: BorderRadius.circular(4),
  //             ),
  //             BarChartRodData(
  //               toY: cappedPurchase,
  //               color: Constant.RED_PRIMARY,
  //               width: Constant.SIZE_08,
  //               borderRadius: BorderRadius.circular(Constant.SIZE_04),
  //             ),
  //           ]);
  //         }),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
    List<dynamic> filteredMonthly;

    if (selectedStockTab == StockTab.fuel) {
      final String selectedType = selectedFuelType.trim().toLowerCase();

      filteredMonthly = data.monthlyData?.where((e) {
            final bool monthMatch =
                selectedMonth == 'All' || e.month == selectedMonth;
            return monthMatch;
          }).toList() ??
          [];

      if (!(selectedType.isEmpty || selectedType == "all")) {
        filteredMonthly = filteredMonthly.where((e) {
          final fuelType = (e.fuelType ?? '').toLowerCase().trim();
          return fuelType == selectedType;
        }).toList();
      }
    } else {
      final String selectedType = selectedProductType.toLowerCase().trim();
      filteredMonthly = data.monthlyData?.where((e) {
            final typeMatch =
                (e.productType ?? '').toLowerCase().trim() == selectedType;
            final monthMatch =
                selectedMonth == null || e.month == selectedMonth;
            return typeMatch && monthMatch;
          }).toList() ??
          [];
    }

    final salesData = <double>[];
    final purchaseData = <double>[];
    final months = <String>[];
    final fuelTypes = <String>[]; // ✅ new

    for (var entry in filteredMonthly) {
      months.add(entry.month ?? '');
      fuelTypes.add(entry.fuelType ?? '');
      salesData.add(entry.salesKl ?? 0.0);
      purchaseData.add(entry.purchaseKl ?? 0.0);
    }

    final rawMaxY = [
      ...salesData,
      ...purchaseData,
    ].fold<double>(0.0, (max, value) => value > max ? value : max);
    final roundedMaxY = (rawMaxY / 20).ceil() * 20;
    final maxY = roundedMaxY > 100 ? 100.0 : roundedMaxY.toDouble();

    return Column(
      children: [
        _buildBarChart(
            context, salesData, purchaseData, months, fuelTypes, maxY),
      ],
    );
  }

  Widget _buildBarChart(
    BuildContext context,
    List<double> salesData,
    List<double> purchaseData,
    List<String> months,
    List<String> fuelTypes,
    double maxY,
  ) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.start,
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
                reservedSize: 40, // ✅ more vertical space for 2 lines
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index >= months.length) return const SizedBox();

                  final currentMonth = months[index];
                  final fuel = fuelTypes[index];

                  // find middle index for month
                  final firstIndex = months.indexOf(currentMonth);
                  final lastIndex = months.lastIndexOf(currentMonth);
                  final middleIndex = ((firstIndex + lastIndex) / 2).round();

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: Constant.SIZE_04),
                      // ✅ Fuel type (always shown)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          fuel,
                          // style:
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
                      // ✅ Month (only in the middle index of the group)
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
                        )
                      else
                        const SizedBox.shrink(),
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
                (i < salesData.length && salesData[i] > 0) ? salesData[i] : 0.1;
            final purchaseValue =
                (i < purchaseData.length && purchaseData[i] > 0)
                    ? purchaseData[i]
                    : 0.1;

            final cappedSales = math.min(salesValue, maxY);
            final cappedPurchase = math.min(purchaseValue, maxY);

            return BarChartGroupData(x: i, barRods: [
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
                borderRadius: BorderRadius.circular(Constant.SIZE_04),
              ),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, List<dynamic> list) {
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Constant.SIZE_10),
        child: Text(
          "No transactions available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: list.length,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const DividerWidget(),
      itemBuilder: (context, index) {
        final item = list[index];
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item['date'] ?? '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Text(" : "),
            Expanded(
              child: Align(
                alignment: Alignment.topRight,
                child: Text(
                  item['amount'] ?? '',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "Error loading data",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget buildDropdownField(
    BuildContext context, {
    required String label,
    required String selectedValue,
    required String selecedType,
    required String? errorText,
    required Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "",
              child: CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                initialSelectedValue: selectedValue,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.SIZE_10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              border: Border.all(
                color: errorText != null
                    ? Constant.RED_PRIMARY
                    : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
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
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.SIZE_10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue ?? title,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    textAlign: TextAlign.left,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                    height: Constant.SIZE_10,
                    width: Constant.SIZE_10,
                    child: SvgPicture.asset(
                      ImageAndSvgUtils.ARROW_DOWN_SVG,
                    ),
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
