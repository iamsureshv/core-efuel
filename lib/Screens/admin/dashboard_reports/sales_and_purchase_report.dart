import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_fuel_model.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_non_fuel_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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

  String? selectedMonth;
  String? selectedYear = "2025";

  String selectedFuelType = "MS";
  String selectedProductType = "lubricant";

  String petrolPumpId = "2";

  String getDashboardParams({
    required StockTab tab,
    required String petrolPumpId,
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

  Widget buildMainContainer(BuildContext context, data) {
    final model = _getTypedModel(data);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              _buildTabHeader(context),
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              _buildFilterRow(context),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildFuelChartAndList(context, model)
            ],
          ),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        buildTotalQuantity(context, data),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() => selectedSalesTab = SalesTab.sales);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedSalesTab == SalesTab.sales
                            ? Constant.GREEN_PRIMARY
                            : Constant.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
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
                        setState(() => selectedSalesTab = SalesTab.purchase);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedSalesTab == SalesTab.purchase
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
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

    final String selectedType = selectedFuelType;

    List<dynamic> filteredMonthly;
    if (selectedStockTab == StockTab.fuel) {
      filteredMonthly =
          data.monthlyData?.where((e) => e.fuelType == selectedType).toList() ??
              [];
    } else {
      filteredMonthly = data.monthlyData
              ?.where((e) => e.productType == selectedType)
              .toList() ??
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
              final type = tx.type?.toLowerCase();
              return selectedSalesTab == SalesTab.sales
                  ? ['sale', 'sales'].contains(type)
                  : type == 'purchase';
            })
            .map((e) => {
                  "date": e.date ?? '',
                  "amount": "${e.quantityKl ?? 0.0} KL",
                })
            .toList() ??
        [];

    return _buildTransactionList(context, filteredList);
  }

  Widget buildTotalQuantity(BuildContext context, data) {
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
                      model.totalSalesKl.toString() ?? "",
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
              border: Border.all(color: Constant.BLACK_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        color: Constant.BLACK_PRIMARY,
                        size: Constant.CONTAINER_SIZE_12),
                    SizedBox(width: Constant.SIZE_05),
                    Text(
                      "Purchase",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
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
                      color: Constant.BLACK_PRIMARY,
                    ),
                    SizedBox(width: Constant.SIZE_05),
                    Text(
                      model.totalPurchaseKl.toString(),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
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
    return Row(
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
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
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
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    return SizedBox(
      // width: Constant.CONTAINER_SIZE_250,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            selectedStockTab.name == "fuel"
                ? Expanded(
                    child: buildDropdownField(
                      context,
                      label: "Fuel Type",
                      selectedValue: selectedFuelType,
                      selecedType: "fuel_type",
                      errorText: null,
                      onSelected: (val) =>
                          setState(() => selectedFuelType = val),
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
                items: ListUtil.monthList,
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
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFuelChartAndList(
    BuildContext context,
    data,
  ) {
    List<dynamic> filteredMonthly;
    if (selectedStockTab == StockTab.fuel) {
      final String selectedType = selectedFuelType;
      filteredMonthly = data.monthlyData
              ?.where((e) =>
                  (e.fuelType ?? '').toLowerCase().trim() ==
                  selectedType.toLowerCase().trim())
              .toList() ??
          [];
    } else {
      final String selectedType = selectedProductType;

      filteredMonthly = data.monthlyData
              ?.where((e) =>
                  (e.productType ?? '').toLowerCase().trim() ==
                  selectedType.toLowerCase().trim())
              .toList() ??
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
    debugPrint("Filtered months: ${filteredMonthly.map((e) => e.month)}");
    debugPrint("Sales data: $salesData");
    debugPrint("Purchase data: $purchaseData");

    final maxY = [
      ...salesData,
      ...purchaseData,
    ].fold<double>(0.0, (max, value) => value > max ? value : max);

    return Column(
      children: [
        _buildBarChart(context, salesData, purchaseData, months, maxY),
      ],
    );
  }

  Widget _buildBarChart(
    BuildContext context,
    List<double> salesData,
    List<double> purchaseData,
    List<String> months,
    double maxY,
  ) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY == 0 ? 10 : maxY * 1.2, // Dynamic scale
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
                  style: TextStyle(fontSize: Constant.CONTAINER_SIZE_10),
                ),
                interval: maxY == 0 ? 1 : (maxY / 4),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  if (value.toInt() >= months.length) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: Constant.SIZE_04),
                    child: Text(
                      months[value.toInt()].substring(0, 3),
                      style: TextStyle(fontSize: Constant.CONTAINER_SIZE_12),
                    ),
                  );
                },
              ),
            ),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          barGroups: List.generate(months.length, (i) {
            return BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: salesData[i],
                color: Constant.GREEN_PRIMARY,
                width: Constant.CONTAINER_SIZE_10,
                borderRadius: BorderRadius.circular(4),
              ),
              BarChartRodData(
                toY: purchaseData[i],
                color: Constant.BLACK_PRIMARY,
                width: Constant.CONTAINER_SIZE_10,
                borderRadius: BorderRadius.circular(Constant.SIZE_04),
              ),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, displayList) {
    if (displayList.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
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
      itemCount: displayList.length,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const DividerWidget(),
      itemBuilder: (context, index) {
        final item = displayList[index];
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
                    Constant.CONTAINER_SIZE_14),
              ),
            ),
            const Text(":"),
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
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              border: Border.all(
                color: errorText != null
                    ? Constant.RED_PRIMARY
                    : const Color(0xFF666666),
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
            height: Constant.CONTAINER_SIZE_42,
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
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
