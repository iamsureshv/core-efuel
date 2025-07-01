import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/model/get_cso_reports_view_model.dart';
import 'package:efuelsoft/model/view_cso_report_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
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

class ViewCsoReportScreen extends ConsumerStatefulWidget {
  const ViewCsoReportScreen({
    super.key,
    required this.isEdit,
    required this.serialNo,
    required this.selectedMonth,
  });

  final bool isEdit;
  final String serialNo;
  final String selectedMonth;
  @override
  ConsumerState<ViewCsoReportScreen> createState() =>
      _ViewCsoReportScreenState();
}

class _ViewCsoReportScreenState extends ConsumerState<ViewCsoReportScreen> {
  StockTab selectedTab = StockTab.firstHalf;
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
      'serialNo': widget.serialNo,
      'partUrl': NetworkUrl.viewCsoReportsUrl,
    });
    final fuelTypes = ref.watch(viewCSOReportsProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Update CSO Reports" : "Add CSO Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              fuelTypes.whenOrNull(data: (data) {
                Utils.printLog("Date $data");
                return NavUtil.navigateToPushScreen(
                    context,
                    CSOReportTabScreen(
                        fuelData: data,
                        isEdit: true,
                        selectedMonth: widget.selectedMonth));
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
              Column(
                children: [
                  if (!widget.isEdit)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: Constant.WHITE_PRIMARY,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                ref.invalidate(selectedImageProvider);

                                setState(
                                    () => selectedTab = StockTab.firstHalf);
                              },
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    selectedTab == StockTab.firstHalf
                                        ? Constant.GREEN_PRIMARY
                                        : Colors.transparent,
                                // padding: EdgeInsets.symmetric(horizontal: 5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                'First Half',
                                style: AppStyles.customTextStyle(
                                  context,
                                  selectedTab == StockTab.firstHalf
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                ref.invalidate(selectedImageProvider);
                                ref.invalidate(fuelListProvider);

                                setState(
                                    () => selectedTab = StockTab.secondHalf);
                              },
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    selectedTab == StockTab.secondHalf
                                        ? Constant.GREEN_PRIMARY
                                        : Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                'Second Half',
                                style: AppStyles.customTextStyle(
                                  context,
                                  selectedTab == StockTab.secondHalf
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
                  Expanded(
                    child: selectedTab == StockTab.firstHalf
                        ? ViewCSOReportScreen(
                            isEdit: widget.isEdit, fuelData: fuelTypes)
                        : ViewCSOReportScreen(
                            isEdit: widget.isEdit, fuelData: fuelTypes),
                  ),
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
  const ViewCSOReportScreen({super.key, required this.isEdit, this.fuelData});

  final bool isEdit;
  final AsyncValue<ViewCsoListModel>? fuelData;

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
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date & S.No',
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildDetailRow('Date From', data.fromDate ?? 'N/A'),
                        const Divider(
                          color: Color(0xFFC6C6C6),
                          thickness: 0.5,
                        ),
                        _buildDetailRow('Date To', data.toDate ?? 'N/A'),
                        const Divider(
                          color: Color(0xFFC6C6C6),
                          thickness: 0.5,
                        ),
                        _buildDetailRow('Serial Number',
                            data.serialNumber.toString() ?? 'N/A'),
                      ],
                    ),
                  ),
                ),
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
                    children: data.csoDetailResponse!.map((item) {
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
                                'Opening Stock', item.openingStock.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow('Receipt', item.receipt.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow('Total', item.total.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow('Sale Stock', item.sale.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow('Balance', item.balance.toString()),
                            const Divider(
                                color: Color(0xFFC6C6C6), thickness: 0.5),
                            _buildDetailRow(
                                'Shortage', item.shortage.toString()),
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
