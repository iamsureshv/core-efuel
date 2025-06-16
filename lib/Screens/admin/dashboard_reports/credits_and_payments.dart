import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
import 'package:efuelsoft/model/dashboard_models/payment_and_credit_model.dart';
import 'package:efuelsoft/model/payment_recived_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CreditAndPaymentReportsScreen extends ConsumerStatefulWidget {
  const CreditAndPaymentReportsScreen({super.key});

  @override
  ConsumerState<CreditAndPaymentReportsScreen> createState() =>
      _CreditAndPaymentReportsScreenState();
}

enum CreditTab { credit, payment }

class _CreditAndPaymentReportsScreenState
    extends ConsumerState<CreditAndPaymentReportsScreen> {
  CreditTab selectedCreditTab = CreditTab.credit;
  String? selectedMonth;
  String? selectedYear;

  String? selectedCustomerName;
  String? selectedCustomerId;

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.dboardCreditAndPaymentUrl,
    });

    final creditAndPaymentAsyncValue =
        ref.watch(dashboardCreditAndPaymentProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          // This stays fixed
          buildCustomerListDropDown(context),

          // This expands and scrolls
          Expanded(
            child: SingleChildScrollView(
              child: creditAndPaymentAsyncValue.when(
                data: (data) {
                  return buildMainContainer(context, data);
                },
                loading: () => Center(child: ColorLoader3()),
                error: (_, __) => _buildErrorWidget(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCustomerListDropDown(BuildContext context) {
    return ref.watch(getCreditCustomerListProvider("")).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            // Create map of name -> id
            final customerMap = <String, String>{};

            for (var e in data) {
              final name = e.customerName?.trim();
              final id = e.id?.toString();
              if (name != null && name.isNotEmpty && id != null) {
                customerMap[name] = id;
              }
            }

            final customerNames = customerMap.keys.toList();

            return Container(
              height: Constant.CONTAINER_SIZE_45,
              margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "All Customer",
                items: customerNames,
                selectedValue: selectedCustomerName,
                selectedFilter: selectedCustomerName != null,
                onItemSelected: (value) {
                  Utils.printLog("Selected Customer: $value");
                  setState(() {
                    selectedCustomerName = value;
                    selectedCustomerId = customerMap[value];
                    Utils.printLog("Selected Customer ID: $selectedCustomerId");
                  });
                },
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (_, __) => _buildErrorWidget(context),
        );
  }

  Widget buildMainContainer(
      BuildContext context, DashboardCreditAndPaymentModel data) {
    final model = data;
    return Column(
      children: [
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
          child: Column(
            children: [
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
                        setState(() => selectedCreditTab = CreditTab.credit);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedCreditTab == CreditTab.credit
                            ? Constant.GREEN_PRIMARY
                            : Constant.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                        ),
                      ),
                      child: Text(
                        'Credit Given',
                        style: AppStyles.customTextStyle(
                          context,
                          selectedCreditTab == CreditTab.credit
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
                        setState(() => selectedCreditTab = CreditTab.payment);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedCreditTab == CreditTab.payment
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                        ),
                      ),
                      child: Text(
                        'Payment Received',
                        style: AppStyles.customTextStyle(
                          context,
                          selectedCreditTab == CreditTab.payment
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
              selectedCustomerId != null
                  ? _buildTransactions()
                  : buildFilterTransaction(context, data),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
            ],
          ),
        ),
      ],
    );
  }

  dynamic _getTypedModel(dynamic data) {
    return selectedCreditTab == CreditTab.credit
        ? data as PaymentReceivedModel
        : data as AllCreditCustomerTransactionModel;
  }

  Widget _buildTransactions() {
    final params = jsonEncode({
      'petrolPumpId': 2,
      'customerId': int.tryParse(selectedCustomerId ?? "0"),
      'partUrl': selectedCreditTab == CreditTab.credit
          ? NetworkUrl.getGivenCreditUrl
          : NetworkUrl.addReceivedPaymentUrl,
    });

    Utils.printLog("Params $params");

    final provider = selectedCreditTab == CreditTab.credit
        ? paymentRecivedProvider
        : getAllTransactionProvider;

    final paymentData = ref.watch(provider(params));

    return paymentData.when(
      data: (data) {
        final model = _getTypedModel(data);
        final rawList = model.paymentReciveList ?? [];

        if (rawList.isEmpty) {
          return Center(
            child: Text(
              "No transactions available",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rawList.length,
          separatorBuilder: (_, __) => const DividerWidget(),
          itemBuilder: (context, index) {
            final item = rawList[index];

            return Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "₹ ${item.amount?.toStringAsFixed(2) ?? "0.00"}",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                    SizedBox(height: Constant.SIZE_04),
                    Text(
                      item.date ?? "N/A",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
                trailing: Text(
                  item.fullName ?? "",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, _) => Center(
        child: Text(
          "Error loading data",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
    );
  }

  Widget buildTotalQuantity(BuildContext context, dynamic data) {
    double credit = 0.0;
    double payment = 0.0;

    if (selectedCustomerName != null && selectedCustomerName!.isNotEmpty) {
      // Filter based on selected customer name
      final filtered = data.monthWiseRecordsResponses.where((record) =>
          record.creditCustomerName?.toLowerCase() ==
          selectedCustomerName!.toLowerCase());

      // Sum credit and payment for that customer
      for (final record in filtered) {
        credit += record.creditAmount ?? 0.0;
        payment += record.paymentAmount ?? 0.0;
      }
    } else {
      // Show total credit/payment from top-level data
      credit = data.totalCredit ?? 0.0;
      payment = data.totalPayment ?? 0.0;
    }

    return Row(
      children: [
        // CREDIT
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              border: Border.all(color: Constant.GREEN_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        color: Constant.GREEN_PRIMARY,
                        size: Constant.CONTAINER_SIZE_12),
                    SizedBox(width: Constant.SIZE_04),
                    Text(
                      "Credit Given",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.GREEN_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_12,
                      ),
                    ),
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
                      credit.toStringAsFixed(2),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.GREEN_PRIMARY,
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

        SizedBox(width: Constant.CONTAINER_SIZE_12),

        // PAYMENT
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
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
                      "Payment Received",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_12,
                      ),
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
                      payment.toStringAsFixed(2),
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

  Widget _buildFilterRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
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
          flex: 2,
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
        Expanded(
          flex: 3,
          child: Container(),
        )
      ],
    );
  }

  Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
    final monthWiseData = data.monthWiseRecordsResponses ?? [];

    // Filter by selected customer ID (if selected)
    final customerFilteredData =
        selectedCustomerId != null && selectedCustomerId!.isNotEmpty
            ? monthWiseData
                .where((e) => e.creditCustomerName == selectedCustomerName)
                .toList()
            : monthWiseData;

    // Further filter by month (if selected)
    final filteredData = selectedMonth != null
        ? customerFilteredData.where((e) => e.month == selectedMonth).toList()
        : customerFilteredData;

    final creditGrouped = <String, double>{};
    final paymentGrouped = <String, double>{};

    for (var record in filteredData) {
      final name = record.month ?? 'Unknown';
      final credit = record.creditAmount?.toDouble() ?? 0.0;
      final payment = record.paymentAmount?.toDouble() ?? 0.0;

      creditGrouped[name] = (creditGrouped[name] ?? 0.0) + credit;
      paymentGrouped[name] = (paymentGrouped[name] ?? 0.0) + payment;
    }

    final months = creditGrouped.keys.toList();
    final creditData = months.map((m) => creditGrouped[m] ?? 0.0).toList();
    final paymentData = months.map((m) => paymentGrouped[m] ?? 0.0).toList();

    final maxYValue = [
      ...creditData,
      ...paymentData,
    ].fold<double>(0.0, (prev, curr) => curr > prev ? curr : prev);

    final double roundedMaxY = ((maxYValue / 20000).ceil() * 20000).toDouble();

    return BarChartWithScroll(
      creditData: creditData,
      paymentData: paymentData,
      months: months,
      maxY: roundedMaxY,
    );
  }

  Widget buildFilterTransaction(BuildContext context, dynamic data) {
    if (selectedCreditTab == CreditTab.credit) {
      final creditList = data.creditResponses ?? [];

      final creditMap = creditList.map<Map<String, String>>((e) {
        return {
          "title": e.creditCustomerName?.toString() ?? '',
          "subtitle": e.creditDate?.toString() ?? '',
          "amount": e.creditAmount?.toString() ?? '0.0',
        };
      }).toList();

      return _buildTransactionList(context, creditMap);
    } else {
      final paymentList = data.paymentDashboardResponses ?? [];

      final paymentMap = paymentList.map<Map<String, String>>((e) {
        return {
          "title": e.creditCustomerName?.toString() ?? '',
          "subtitle": e.createdDate?.toString() ?? '',
          "amount": e.paymentAmount?.toString() ?? '0.0',
        };
      }).toList();

      return _buildTransactionList(context, paymentMap);
    }
  }

  Widget _buildTransactionList(
      BuildContext context, List<Map<String, String>> list) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          "No records available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: list.length,
      separatorBuilder: (_, __) => const DividerWidget(),
      itemBuilder: (context, index) {
        final item = list[index];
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
                  item['title'] ?? '',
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
                    item['amount'] ?? '',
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
      },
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
            height: 40,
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
                        onTap: () {
                          setState(() {
                            selectedCustomerName = null;
                            selectedCustomerId = null;
                          });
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

class BarChartWithScroll extends StatefulWidget {
  final List<double> creditData;
  final List<double> paymentData;
  final List<String> months;
  final double maxY;

  const BarChartWithScroll({
    super.key,
    required this.creditData,
    required this.paymentData,
    required this.months,
    required this.maxY,
  });

  @override
  State<BarChartWithScroll> createState() => _BarChartWithScrollState();
}

class _BarChartWithScrollState extends State<BarChartWithScroll> {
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
    final barWidth = Constant.CONTAINER_SIZE_40;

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
                    child: SizedBox(
                      width: widget.months.length * barWidth,
                      height: Constant.CONTAINER_SIZE_200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: widget.maxY == 0 ? 10000 : widget.maxY,
                          barTouchData: BarTouchData(enabled: false),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                interval: 20000,
                                getTitlesWidget: (value, _) {
                                  final int intValue = value.toInt();
                                  if (intValue % 20000 != 0) return SizedBox();
                                  return Text(
                                    '${(intValue ~/ 1000)}k',
                                    style: TextStyle(
                                        fontSize: Constant.CONTAINER_SIZE_10),
                                  );
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, _) {
                                  if (value.toInt() >= widget.months.length) {
                                    return const SizedBox();
                                  }
                                  return Padding(
                                    padding:
                                        EdgeInsets.only(top: Constant.SIZE_04),
                                    child: Text(
                                      widget.months[value.toInt()]
                                          .substring(0, 3),
                                      style: TextStyle(
                                          fontSize: Constant.CONTAINER_SIZE_12),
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
                          barGroups: List.generate(widget.months.length, (i) {
                            return BarChartGroupData(x: i, barRods: [
                              BarChartRodData(
                                toY: widget.creditData[i],
                                color: Constant.GREEN_PRIMARY,
                                width: Constant.CONTAINER_SIZE_10,
                                borderRadius:
                                    BorderRadius.circular(Constant.SIZE_04),
                              ),
                              BarChartRodData(
                                toY: widget.paymentData[i],
                                color: Constant.BLACK_PRIMARY,
                                width: Constant.CONTAINER_SIZE_10,
                                borderRadius:
                                    BorderRadius.circular(Constant.SIZE_04),
                              ),
                            ]);
                          }),
                        ),
                      ),
                    ),
                  ),
                  // Toggle scroll button
                  // Positioned(
                  //   right: 0,
                  //   top: 0,
                  //   bottom: 0,
                  //   child: IconButton(
                  //     icon:
                  //         Icon(_atEnd ? Icons.arrow_back : Icons.arrow_forward),
                  //     onPressed: _toggleScroll,
                  //   ),
                  // ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _toggleScroll,
                      child: _atEnd
                          ? const ShimmerArrows(
                              direction: ShimmerArrowDirection.backward)
                          : const ShimmerArrows(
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
