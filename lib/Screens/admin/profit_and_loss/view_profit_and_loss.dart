import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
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
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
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

enum StockTab { firstHalf, secondHalf }

class ViewProfitAndLossScreen extends ConsumerStatefulWidget {
  const ViewProfitAndLossScreen({
    super.key,
    // required this.isEdit,
    // required this.serialNo,
    required this.selectedMonth,
  });

  // final bool isEdit;
  // final String serialNo;
  final String selectedMonth;
  @override
  ConsumerState<ViewProfitAndLossScreen> createState() =>
      _ViewProfitAndLossScreenState();
}

class _ViewProfitAndLossScreenState
    extends ConsumerState<ViewProfitAndLossScreen> {
  StockTab selectedTab = StockTab.firstHalf;
  bool _isLoading = false;

  bool isFuelSelected = true;
  List<Map<String, dynamic>> selectedFuelTypes = [];
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': 2,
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
        title: "Add Profit and Loss Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              // fuelTypes.whenOrNull(data: (data) {
              //   Utils.printLog("Date $data");
              //   return NavUtil.navigateToPushScreen(
              //       context,
              //       CSOReportTabScreen(
              //           fuelData: data,
              //           isEdit: true,
              //           selectedMonth: widget.selectedMonth));
              // });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: ViewCSOReportScreen(fuelData: fuelTypes)),
                ],
              ),
              if (_isLoading) Center(child: ColorLoader3()),
            ],
          ),
        ),
      ),
    );
  }
}

class ViewCSOReportScreen extends ConsumerStatefulWidget {
  const ViewCSOReportScreen({super.key, this.fuelData});

  // final bool isEdit;
  final AsyncValue<ViewProfitAndLossModel>? fuelData;

  @override
  ConsumerState<ViewCSOReportScreen> createState() =>
      _ViewCSOReportScreenState();
}

class _ViewCSOReportScreenState extends ConsumerState<ViewCSOReportScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: widget.fuelData!.when(
          data: (data) {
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

            return ListView(
              padding: const EdgeInsets.all(10),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    "CSO Report Details",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_18),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Column(
                    children: data.profitLoss!.map((item) {
                      return Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(
                                'Fuel Type', item.fuelType ?? 'N/A'),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Sales Volume', item.salesVolume.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Stock Volume', item.stockVolume.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Sales Margin', item.salesMargin.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Dealer Margin', item.dealerMargin.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow('Expanse', item.expense.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Profit/Loss', item.profitAndLoss.toString()),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                )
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
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(
            ":",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value,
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
    );
  }
}
