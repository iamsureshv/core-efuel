import 'dart:convert';
// import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/audit_reports/add_new_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/audit_reports/view_month_audit_reports.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/view_certificate.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/view_cso_reports.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class AllAuditReportsList extends ConsumerStatefulWidget {
  const AllAuditReportsList({super.key});

  AllAuditReportsListState createState() => AllAuditReportsListState();
}

class AllAuditReportsListState extends ConsumerState<AllAuditReportsList> {
  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getAllAuditReportsUrl,
    });

    final nonFuelSaleDetails = ref.watch(getAllAuditReportProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Audit Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
        child: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              builder: (context) => FuelInputDialog(
                fuelType: '',
                child: AddNewAuditReportBottomSheet(
                    header: "Add Custom Report Name", isEdit: false),
              ),
            );
          },
          shape: const CircleBorder(),
          child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Expanded(
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("Audit Report data: $data");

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
                    itemCount: data.auditReportTypeList!.length,
                    padding: EdgeInsets.only(
                        top: Constant.SIZE_08, left: 5, right: 5),
                    itemBuilder: (context, monthIndex) {
                      final month = data.auditReportTypeList![monthIndex];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 4.0, horizontal: Constant.SIZE_08),
                            child: GestureDetector(
                              onTap: () {
                                ref.invalidate(viewComplainesProvider);
                                NavUtil.navigateToPushScreen(context,
                                    ViewMonthAuditReportList(auditType: month));
                              },
                              child: Container(
                                decoration:
                                    AppStyles.listCardContainerDecoration(
                                        context),
                                child: ListTile(
                                  title: Text(
                                    month ?? "",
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
    );
  }
}
