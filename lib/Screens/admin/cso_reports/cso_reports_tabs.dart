import 'dart:io';

import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/model/view_cso_report_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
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

enum StockTab { firstHalf, secondHalf }

class CSOReportTabScreen extends ConsumerStatefulWidget {
  const CSOReportTabScreen({
    super.key,
    required this.isEdit,
    this.fuelData,
    required this.selectedMonth,
  });

  final bool isEdit;
  final ViewCsoListModel? fuelData;
  final String selectedMonth;

  @override
  ConsumerState<CSOReportTabScreen> createState() => _CSOReportTabScreenState();
}

class _CSOReportTabScreenState extends ConsumerState<CSOReportTabScreen> {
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
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Update CSO Reports" : "Add CSO Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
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
                        ? CreateCSOReportScreen(
                            isEdit: widget.isEdit,
                            selectedMonth: widget.selectedMonth,
                            fuelData: widget.fuelData,
                          )
                        : CreateCSOReportScreen(
                            isEdit: widget.isEdit,
                            selectedMonth: widget.selectedMonth,
                            fuelData: widget.fuelData,
                          ),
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
