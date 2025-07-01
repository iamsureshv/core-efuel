import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/profit_and_loss/create_profit_and_loss.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/model/get_cso_reports_view_model.dart';
import 'package:efuelsoft/model/view_cso_report_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_profit_and_loss_model.dart';
import 'package:efuelsoft/provider/CSOReportsProvider/dso_reports_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class ViewProfitAndLossScreen extends ConsumerStatefulWidget {
  const ViewProfitAndLossScreen({
    super.key,
    required this.selectedMonth,
  });

  final String selectedMonth;
  @override
  ConsumerState<ViewProfitAndLossScreen> createState() =>
      _ViewProfitAndLossScreenState();
}

class _ViewProfitAndLossScreenState
    extends ConsumerState<ViewProfitAndLossScreen> {
  bool _isLoading = false;

  bool isFuelSelected = true;
  List<Map<String, dynamic>> selectedFuelTypes = [];
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'monthYear': widget.selectedMonth,
      'partUrl': NetworkUrl.viewProfitLossUrl,
    });
    final fuelTypes = ref.watch(viewProfitAndLossProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Profit and Loss Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              fuelTypes.whenOrNull(data: (data) {
                Utils.printLog("Date $data");
                ref.invalidate(getProfitAndLossByMonthProvider);
                return NavUtil.navigateToPushScreen(
                  context,
                  CreatetProfitAndLossScreen(
                    profitAndLossData: data,
                    isEdit: true,
                    selectedMonth: widget.selectedMonth,
                  ),
                );
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              fuelTypes.when(
                data: (profitAndLossData) {
                  final data = profitAndLossData.data;

                  if (data == null) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_18,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(child: ViewCSOReportScreen(fuelData: data)),
                    ],
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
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
          ),
        ),
      ),
    );
  }
}

class ViewCSOReportScreen extends ConsumerStatefulWidget {
  const ViewCSOReportScreen({super.key, this.fuelData});

  final Data? fuelData;

  @override
  ConsumerState<ViewCSOReportScreen> createState() =>
      _ViewCSOReportScreenState();
}

class _ViewCSOReportScreenState extends ConsumerState<ViewCSOReportScreen> {
  @override
  Widget build(BuildContext context) {
    final data = widget.fuelData;

    final fuelInputs = data?.fuelResponseForProfitLosses ?? [];
    final nonFuelInputs = data?.nonFuelResponseForProfitLosses ?? [];
    final expenseInputs = data?.expenseResponseForProfitLosses ?? [];
    final totalFuelRevenue = data?.totalFuelRevenue ?? 0.0;
    final nonFuelRevenue = data?.totalNonFuelRevenue ?? 0.0;
    final miscellaneous = data?.miscellaneous ?? 0.0;
    final dealerMargin = data?.dealerMargin ?? 0.0;
    final totalExpense = data?.totalExpense ?? 0.0;
    final totalProfitAndLoss = data?.profitAndLoss ?? 0.0;

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle("Fuel"),
                    _buildAmountRow("Dealer Margin", dealerMargin),
                    ...fuelInputs.map<Widget>((item) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(item.fuelType ?? '',
                              style: AppStyles.customTextStyle(context,
                                  Constant.BLACK_PRIMARY, FontWeight.w500, 16)),
                          _buildAmountRow(
                              "Sales Volume", "${item.saleVolume} KL"),
                          const DividerWidget(),
                          _buildAmountRow("Sales Margin", item.sellerMargin),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle("Non-fuel"),
                    ...nonFuelInputs.asMap().entries.map<Widget>((entry) {
                      final index = entry.key;
                      final item = entry.value;

                      return Column(
                        children: [
                          _buildAmountRow(
                              item.productCategory ?? '', item.totalPrice),
                          if (index != nonFuelInputs.length - 1)
                            const DividerWidget(), // Your custom Divider widget or Divider()
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle("Miscellaneous"),
                    _buildAmountRow("Miscellaneous", miscellaneous),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle("Expense"),
                    ...expenseInputs.asMap().entries.map<Widget>((entry) {
                      final index = entry.key;
                      final item = entry.value;

                      return Column(
                        children: [
                          _buildAmountRow(
                              item.expenseType ?? '', item.totalAmount),
                          if (index != expenseInputs.length - 1)
                            const DividerWidget(), // Use your custom divider here
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle("Total"),
                    _buildAmountRow("Dealer Margin", dealerMargin),
                    const DividerWidget(),
                    _buildAmountRow("Total Fuel Revenue", totalFuelRevenue),
                    const DividerWidget(),
                    _buildAmountRow("Total Non-fuel Revenue", nonFuelRevenue),
                    const DividerWidget(),
                    _buildAmountRow("Total Expense", "$totalExpense"),
                    const DividerWidget(),
                    _buildAmountRow("Miscellaneous", "$miscellaneous"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_55,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Profit/Loss",
                        style: AppStyles.customTextStyle(context,
                            Constant.BLACK_PRIMARY, FontWeight.w600, 18)),
                    Text("₹ ${totalProfitAndLoss.toStringAsFixed(2)}",
                        style: AppStyles.customTextStyle(context,
                            Constant.GREEN_PRIMARY, FontWeight.w600, 20)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        title,
        style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
            FontWeight.w600, Constant.CONTAINER_SIZE_18),
      ),
    );
  }

  Widget _buildAmountRow(String label, dynamic amount) {
    double? parsedAmount;

    // Try to extract numeric value from string if needed
    if (amount is num) {
      parsedAmount = amount.toDouble();
    } else if (amount is String) {
      final numericMatch = RegExp(r'-?\d+(\.\d+)?').firstMatch(amount);
      if (numericMatch != null) {
        parsedAmount = double.tryParse(numericMatch.group(0)!);
      }
    }

    final isNegative = parsedAmount != null && parsedAmount < 0;
    final displayAmount = amount is num
        ? NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(amount)
        : amount.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
          Text(
            displayAmount,
            style: AppStyles.customTextStyle(
              context,
              isNegative ? Constant.RED_PRIMARY : Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }
}
