import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/audit_reports/add_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/expense/add_other_expenses_bottom_sheet.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

class ViewAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final String date;
  // final int id;

  const ViewAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.date,
  });

  @override
  ConsumerState<ViewAuditReportBottomSheet> createState() =>
      _ViewAuditReportBottomSheetState();
}

class _ViewAuditReportBottomSheetState
    extends ConsumerState<ViewAuditReportBottomSheet> {
  bool _showImage = true;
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

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'date': widget.date,
      'petrolPumpId': petrolPumpId,
      'auditReportType': widget.header,
      'partUrl': NetworkUrl.viewAuditReportUrl
    });
    final auditDetails = ref.watch(viewAuditReportDetailsProvider(params));
    return Stack(
      children: [
        auditDetails.when(
          data: (data) {
            return Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 10,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    // const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            data.auditData?.date ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: () {
                              NavUtil.onBackPressed(context);
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                barrierColor: Colors.black54,
                                builder: (context) => FuelInputDialog(
                                  fuelType: '',
                                  child: AddAuditReportBottomSheet(
                                      header: widget.header,
                                      isEdit: true,
                                      data: data.auditData),
                                ),
                              );
                            },
                            icon: SvgPicture.asset(
                              ImageAndSvgUtils.EDIT_SVG,
                              color: Constant.GREEN_PRIMARY,
                              width: 20,
                              height: 20,
                            ),
                          ),
                        )
                      ],
                    ),
                    if (_showImage)
                      Container(
                        width: double.infinity,
                        height: Constant.CONATAINER_SIZE_400,
                        color: Constant.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {},
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: Constant.CONTAINER_SIZE_10,
                                        right: Constant.CONTAINER_SIZE_10),
                                    child: Container(
                                      height: double.infinity,
                                      width: double.infinity,
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              Constant.SIZE_10),
                                          child: (data.auditData?.base64Image !=
                                                  null)
                                              ? Image.memory(
                                                  base64Decode(data.auditData
                                                          ?.base64Image ??
                                                      ""),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                      color: Colors.grey[200],
                                                      child: const Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          color: Colors.grey,
                                                          size: 50,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                )
                                              : Image.asset(
                                                  ImageAndSvgUtils.NO_IMAGE_JPG,
                                                  fit: BoxFit.cover,
                                                )),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Remarks",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                          const SizedBox(height: 10),
                          Text(data.auditData?.auditRemark ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF666666),
                                  FontWeight.w400,
                                  14)),
                        ],
                      ),
                    const SizedBox(height: 32),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: AppStyles.alertBoxButtonStyle(),
                                onPressed: () {
                                  setState(() {
                                    _showImage = !_showImage;
                                  });
                                },
                                child: Text(
                                  _showImage ? 'View Remarks' : 'View Image',
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.WHITE_PRIMARY,
                                    FontWeight.w500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => SizedBox(
            height: 220,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
          error: (error, stack) => Center(
            child: Text(
              "$error",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        )
      ],
    );
  }
}
