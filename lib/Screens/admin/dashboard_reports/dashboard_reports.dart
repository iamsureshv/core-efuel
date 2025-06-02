import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/dashboard_reports/credits_and_payments.dart';
import 'package:efuelsoft/Screens/admin/dashboard_reports/profit_and_loss_reports.dart';
import 'package:efuelsoft/Screens/admin/dashboard_reports/sales_and_purchase_report.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class DashboardReportsScreen extends ConsumerStatefulWidget {
  const DashboardReportsScreen({super.key});

  @override
  ConsumerState<DashboardReportsScreen> createState() =>
      _DashboardReportsScreenState();
}

class _DashboardReportsScreenState
    extends ConsumerState<DashboardReportsScreen> {
  String? selectedReport = 'Sales & Purchase';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          centerTitle: true,
          leading: Opacity(opacity: 0, child: Container()),
          title: Center(
            child: Text(
              "Dashboard",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
          actions: [
            Opacity(opacity: 0, child: Container()),
          ]),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                child: _buildSelectionField(
                  context: context,
                  title: "Select Report",
                  items: ListUtil.creditRequestList,
                  selectedValue: selectedReport,
                  selectedFilter: selectedReport != null ? true : false,
                  onItemSelected: (value) {
                    Utils.printLog("Selected Month $value");
                    setState(() {
                      selectedReport = value;
                    });
                  },
                ),
              ),

              // Main Report Content
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (selectedReport == "Sales & Purchase") {
                      return const SalesAndPurchaseReportsScreen();
                    } else if (selectedReport == "Profit & Loss") {
                      return const ProfitAndLossReportsScreen();
                    } else if (selectedReport == "Credit & Payment") {
                      return const CreditAndPaymentReportsScreen();
                    } else {
                      return const Center(
                          child: Text("Please select a report"));
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(1, ref, context),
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
            height: Constant.CONTAINER_SIZE_43,
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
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
                    child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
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
