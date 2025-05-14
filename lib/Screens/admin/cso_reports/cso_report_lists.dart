import 'dart:convert';
// import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/view_cso_reports.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CSOReoprtsList extends ConsumerStatefulWidget {
  const CSOReoprtsList({super.key});

  CSOReoprtsListState createState() => CSOReoprtsListState();
}

class CSOReoprtsListState extends ConsumerState<CSOReoprtsList> {
  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'year': "2025",
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.csoReportsUrl,
    });

    final nonFuelSaleDetails = ref.watch(getCSOReportsProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "CSO Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Expanded(
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("fuelCreditDetails data: $data");

                  if (data == null) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_18),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: data.length,
                    padding: EdgeInsets.only(
                        top: Constant.SIZE_08, left: 5, right: 5),
                    itemBuilder: (context, monthIndex) {
                      final month = data[monthIndex];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 4.0, horizontal: Constant.SIZE_08),
                            child: GestureDetector(
                              onTap: () {
                                final serialNo = (month.serialNos == null ||
                                        month.serialNos!.isEmpty)
                                    ? "0"
                                    : month.serialNos!.first;

                                Utils.printLog(serialNo);

                                if (serialNo == "0") {
                                  NavUtil.navigateToPushScreen(
                                    context,
                                    CSOReportTabScreen(
                                        isEdit: false,
                                        selectedMonth: month.month ?? ""
                                        // isSelected: StockTab.firstHalf,
                                        ),
                                  );
                                } else {
                                  ref.invalidate(viewCSOReportsProvider);

                                  NavUtil.navigateToPushScreen(
                                    context,
                                    ViewCsoReportScreen(
                                        isEdit: false,
                                        serialNo: serialNo,
                                        selectedMonth: month.month ?? ""),
                                  );
                                }
                              },
                              child: Container(
                                decoration:
                                    AppStyles.listCardContainerDecoration(
                                        context),
                                child: ListTile(
                                  title: Text(
                                    month.month ?? "",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                  trailing: SvgPicture.asset(
                                      ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
          ],
        ),
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      // floatingActionButton: Padding(
      //   padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
      //   child: FloatingActionButton(
      //     backgroundColor: Constant.GREEN_PRIMARY,
      //     foregroundColor: Constant.WHITE_PRIMARY,
      //     onPressed: () {
      //       NavUtil.navigateToPushScreen(
      //         context,
      //         CSOReportTabScreen(
      //           isEdit: false,
      //           // isSelected: StockTab.firstHalf,
      //         ),
      //       );
      //     },
      //     shape: const CircleBorder(),
      //     child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
      //   ),
      // ),
      // floatingActionButton: ,
    );
  }
}
