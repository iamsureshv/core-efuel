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
      'selectedMonth': selectedMonth == "All" ? " " : selectedMonth,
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
              Row(
                children: [
                  TextButton.icon(
                    iconAlignment: IconAlignment.start,
                    onPressed: () {},
                    label: Text(
                      "Sales",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_12),
                    ),
                    icon: const Icon(Icons.circle,
                        size: 12, color: Constant.GREEN_PRIMARY),
                  ),
                  TextButton.icon(
                    iconAlignment: IconAlignment.start,
                    onPressed: () {},
                    label: Text(
                      "Purchase",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_12),
                    ),
                    icon: const Icon(Icons.circle,
                        size: 12, color: Constant.RED_PRIMARY),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildFuelChartAndList(context, model),
              Text(
                selectedMonth ?? "",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              buildTotalQuantity(context, data),
            ],
          ),
        ),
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
                          // int currentMonthIndex = DateTime.now().month - 1;
                          setState(() {
                            // selectedMonth =
                            //     ListUtil.monthList[currentMonthIndex];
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
                          // int currentMonthIndex = DateTime.now().month - 1;
                          setState(() {
                            // selectedMonth =
                            //     ListUtil.monthList[currentMonthIndex];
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

    print("🔍 FILTER START");
    print("➡ selectedStockTab: $selectedStockTab");
    print("➡ selectedFuelType: $selectedFuelType");
    print("➡ selectedProductType: $selectedProductType");
    print("➡ selectedMonth: $selectedMonth");
    print("➡ selectedSalesTab: $selectedSalesTab");

    String normalizeMonth(String raw) {
      if (raw.isEmpty) return "";
      try {
        final parsed = DateFormat("MMMM").parse(raw); // Try full month
        return DateFormat("MMMM").format(parsed);
      } catch (_) {
        try {
          final parsed = DateFormat("MMM").parse(raw); // Try short month
          return DateFormat("MMMM").format(parsed);
        } catch (_) {
          return raw; // fallback: return as is
        }
      }
    }

    final normalizedSelectedMonth =
        selectedMonth != null ? normalizeMonth(selectedMonth!) : null;

    if (selectedStockTab == StockTab.fuel) {
      final String selectedType = selectedFuelType.trim().toLowerCase();
      filteredMonthly = data.monthlyData?.where((e) {
            final fuel = (e.fuelType ?? '').toLowerCase().trim();
            final typeMatch = selectedType.isEmpty || fuel == selectedType;

            final rawMonth = (e.month ?? '').trim();
            final normalizedMonth = normalizeMonth(rawMonth);

            final monthMatch = normalizedSelectedMonth == null ||
                normalizedMonth == normalizedSelectedMonth;

            print("📊 MonthlyData(Fuel) => fuel:$fuel | rawMonth:$rawMonth "
                "| normalized:$normalizedMonth | typeMatch:$typeMatch | monthMatch:$monthMatch");

            return typeMatch && monthMatch;
          }).toList() ??
          [];
    } else {
      final String selectedType = selectedProductType.trim().toLowerCase();
      filteredMonthly = data.monthlyData?.where((e) {
            final product = (e.productType ?? '').toLowerCase().trim();
            final typeMatch = selectedType.isEmpty || product == selectedType;

            final rawMonth = (e.month ?? '').trim();
            final normalizedMonth = normalizeMonth(rawMonth);

            final monthMatch = normalizedSelectedMonth == null ||
                normalizedMonth == normalizedSelectedMonth;

            print(
                "📊 MonthlyData(Product) => product:$product | rawMonth:$rawMonth "
                "| normalized:$normalizedMonth | typeMatch:$typeMatch | monthMatch:$monthMatch");

            return typeMatch && monthMatch;
          }).toList() ??
          [];
    }

    final salesData = <double>[];
    final purchaseData = <double>[];
    final months = <String>[];

    for (var entry in filteredMonthly) {
      months.add(entry.month ?? '');
      if (selectedStockTab == StockTab.fuel) {
        salesData.add(entry.salesKl ?? 0.0);
        purchaseData.add(entry.purchaseKl ?? 0.0);
      } else {
        salesData.add(entry.salesQuantity ?? 0.0);
        purchaseData.add(entry.purchaseQuantity ?? 0.0);
      }
    }

    print("✅ Filtered Monthly Count: ${filteredMonthly.length}");
    print("➡ Months: $months");
    print("➡ SalesData: $salesData");
    print("➡ PurchaseData: $purchaseData");

    final filteredList = model.dailyTransactions
            ?.where((tx) {
              String fuelType = '';
              String productType = '';

              if (selectedStockTab == StockTab.fuel) {
                fuelType = tx.fuelType?.toLowerCase().trim() ?? '';
              } else {
                productType = tx.productType?.toLowerCase().trim() ?? '';
              }

              final type = tx.type?.toLowerCase().trim() ?? '';

              // ✅ Normalize date parsing
              DateTime? parsedDate;
              if (tx.date != null && tx.date!.isNotEmpty) {
                try {
                  parsedDate = DateFormat("dd/MM/yyyy").parse(tx.date!);
                } catch (e) {
                  print("⚠️ Date parsing failed for: ${tx.date} | error:$e");
                }
              }

              // ✅ Type filter
              final matchesType = selectedStockTab == StockTab.fuel
                  ? selectedFuelType.trim().isEmpty ||
                      fuelType == selectedFuelType.toLowerCase().trim()
                  : selectedProductType.trim().isEmpty ||
                      productType == selectedProductType.toLowerCase().trim();

              // ✅ Month filter (normalize both sides)
              bool matchesMonth = true;
              if (normalizedSelectedMonth != null && parsedDate != null) {
                final parsedMonth = DateFormat("MMMM").format(parsedDate);
                matchesMonth = parsedMonth == normalizedSelectedMonth;
              }

              // ✅ Sales/Purchase tab filter
              final isCorrectTab = selectedSalesTab == SalesTab.sales
                  ? type.contains("sale")
                  : type.contains("purchase");

              print("📝 Tx => date:${tx.date}, type:$type, "
                  "fuel:$fuelType, product:$productType | "
                  "matchesType:$matchesType, matchesMonth:$matchesMonth, "
                  "isCorrectTab:$isCorrectTab");

              return isCorrectTab && matchesType && matchesMonth;
            })
            .map((e) => {
                  "date": e.date ?? '',
                  "amount": selectedStockTab == StockTab.fuel
                      ? "${e.quantityKl ?? 0.0} KL"
                      : "${e.quantity ?? 0.0}",
                })
            .toList() ??
        [];

    print("✅ Filtered Daily Count: ${filteredList.length}");
    print("➡ FilteredList: $filteredList");

    return _buildTransactionList(context, filteredList);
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
              border:
                  Border.all(color: Constant.GREEN_PRIMARY.withOpacity(0.2)),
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
                      selectedStockTab == StockTab.fuel
                          ? "${model.totalSalesKl.toString()} KL"
                          : model.totalSalesQuantity.toString(),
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
              border: Border.all(color: Constant.RED_PRIMARY.withOpacity(0.2)),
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
                      selectedStockTab == StockTab.fuel
                          ? "${model.totalPurchaseKl.toString()} KL"
                          : model.totalPurchaseQuantity.toString(),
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
      final String selectedType = selectedProductType.trim().toLowerCase();

      filteredMonthly = data.monthlyData?.where((e) {
            final productType = (e.productType ?? '').toLowerCase().trim();
            final typeMatch = selectedType.isEmpty ||
                selectedType == "all" ||
                productType == selectedType;
            final monthMatch = selectedMonth == null ||
                selectedMonth == "All" ||
                e.month == selectedMonth;
            return typeMatch && monthMatch;
          }).toList() ??
          [];
    }

    final salesData = <double>[];
    final purchaseData = <double>[];
    final months = <String>[];
    final fuelTypes = <String>[];

    for (var entry in filteredMonthly) {
      months.add(entry.month ?? '');
      if (selectedStockTab == StockTab.fuel) {
        // 🚛 Fuel: use salesKl / purchaseKl
        fuelTypes.add(entry.fuelType ?? '');
        salesData.add(entry.salesKl ?? 0.0);
        purchaseData.add(entry.purchaseKl ?? 0.0);
      } else {
        fuelTypes.add(entry.productType ?? '');
        salesData.add(entry.salesQuantity ?? 0.0);
        purchaseData.add(entry.purchaseQuantity ?? 0.0);
      }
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
          context,
          salesData,
          purchaseData,
          months,
          fuelTypes,
          maxY,
        ),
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
    // Each group width (2 bars + some spacing)
    final groupWidth = 40.0; // tweak as needed
    final chartWidth = months.length * groupWidth;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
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
                  selectedStockTab == StockTab.fuel ? 'Kilo Litre' : "Quantity",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
            SizedBox(width: Constant.SIZE_10),

            // ✅ Scrollable Bar Chart
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: chartWidth,
                  height: 220,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: MonthGroupBackground(
                            totalBars: months.length,
                            itemsPerMonth: 4,
                            highlightColor: Constant.GREEN_SECONDARY,
                          ),
                        ),
                      ),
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
                                  final fuel = fuelTypes[index];

                                  final firstIndex =
                                      months.indexOf(currentMonth);
                                  final lastIndex =
                                      months.lastIndexOf(currentMonth);
                                  final middleIndex =
                                      ((firstIndex + lastIndex) / 2).round();

                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(height: Constant.SIZE_04),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          fuel,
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
    // ✅ now barWidth is based on available width excluding left padding
    final barWidth = (size.width - leftPadding) / totalBars;

    for (int i = 0; i < totalBars; i += itemsPerMonth) {
      final monthIndex = i ~/ itemsPerMonth;

      if (monthIndex % 2 == 0) {
        final left = leftPadding + i * barWidth; // shifted by leftPadding
        final right = leftPadding + (i + itemsPerMonth) * barWidth;

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTRB(left, 0, right, size.height),
          const Radius.circular(12),
        );

        final paint = Paint()..color = highlightColor;
        canvas.drawRRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
