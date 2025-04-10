import 'dart:convert';

import 'package:efuelsoft/Screens/admin/approval_screens/reject_approval_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class FuelCreditApprovalDetailScreen extends ConsumerStatefulWidget {
  final int id;

  const FuelCreditApprovalDetailScreen({
    required this.id,
    super.key,
  });

  FuelApprovedRequestFuelDetailsState createState() =>
      FuelApprovedRequestFuelDetailsState();
}

class FuelApprovedRequestFuelDetailsState
    extends ConsumerState<FuelCreditApprovalDetailScreen> {
  bool formValid = false;
  // Text controllers for input fields
  final TextEditingController _remarkController = TextEditingController();
  Map<int, TextEditingController> quantityControllers = {};
  Map<String, List<String>> vehicleImages = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Utils.printLog(" Selected Credit Id ${widget.id}");
  }

  String? selectedVehicle;

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'partUrl': "efuel/getcreditdetails?",
      'creditReqType': "FUEL"
    });

    final creditDetailsAsync = ref.watch(getFuelCreditDetailsProvider(params));
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: CustomAppBar(
        title: StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            // Utils.showCustomDialogueBox(
            //     context: context,
            //  title: StringsUtil.UNDO_HEADER,
            //     message: StringsUtil.UNDO_MESSAGE,
            //    onConfirm: () {
            NavUtil.onBackPressed(context);
            // });
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      body: Stack(
        children: [
          Container(
            width: width,
            color: Constant.WHITE_SECONDARY,
            child: creditDetailsAsync.when(
              data: (data) {
                if (data == null) {
                  return const Center(child: Text("No Data Available"));
                }
                return Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Constant.CONTAINER_SIZE_16,
                      vertical: Constant.CONTAINER_SIZE_24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    data.first.customerName ?? "",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_24),
                                  ),
                                ),
                                // Align(
                                //   alignment: Alignment.centerLeft,
                                //   child: Text(
                                //     data.first.createdBy ?? "",
                                //     style: AppStyles.customTextStyle(
                                //         context,
                                //         Constant.BLACK_PRIMARY,
                                //         Constant.FONT_WEIGHT_600,
                                //         Constant.CONTAINER_SIZE_24),
                                //   ),
                                // ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    data.first.createdBy ?? "",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18),
                                  ),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_02,
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    data.first.createdDate ?? "",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              StringsUtil.VIEW_DETAILS,
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.GREEN_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_14),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: Constant.CONTAINER_SIZE_10,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                key: Key(selectedVehicle.toString()),
                                itemCount: data.first.vehicleDetails!.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var request =
                                      data.first.vehicleDetails![index];
                                  quantityControllers.putIfAbsent(
                                      request.creditId!,
                                      () => TextEditingController());
                                  return Container(
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    margin: EdgeInsets.symmetric(vertical: 8),
                                    //  color: Constant.WHITE_PRIMARY,
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                          dividerColor: Constant.transparent),
                                      child: ExpansionTile(
                                        key: Key(request.vehicleNumber ?? ""),
                                        initiallyExpanded: selectedVehicle ==
                                            request.vehicleNumber,
                                        onExpansionChanged: (isExpanded) {
                                          setState(() {
                                            selectedVehicle = isExpanded
                                                ? request.vehicleNumber
                                                : null;
                                          });
                                        },
                                        title: Text(
                                          "${index + 1}. ${request.vehicleNumber!.isNotEmpty ? request.vehicleNumber : request.recipientName}",
                                          style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              FontWeight.w500,
                                              Constant.CONTAINER_SIZE_18),
                                        ),
                                        children: [
                                          buildRowsKeyValue(
                                              "Fuel Type ", request.fuelType),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          buildRowsKeyValue(
                                              "Fill Type ", request.fillType),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          buildRowsKeyValue(
                                              "Request Litres ",
                                              request.requestedLitres
                                                  .toString()),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          buildRowsKeyValue("Amount ",
                                              request.price.toString()),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Text("Approve Liters*",
                                                  style: AppStyles.customTextStyle(
                                                      context,
                                                      Constant.BLACK_SECONDARY,
                                                      FontWeight.w400,
                                                      Constant
                                                          .CONTAINER_SIZE_16)),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: TextField(
                                              controller: quantityControllers[
                                                  request.creditId],
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .deny(StringsUtil
                                                        .EMOJI_DENY_REGEX)
                                              ],
                                              style: AppStyles.customTextStyle(
                                                context,
                                                Constant.BLACK_PRIMARY,
                                                Constant.FONT_WEIGHT_400,
                                                Constant.CONTAINER_SIZE_14,
                                              ),
                                              keyboardType:
                                                  TextInputType.visiblePassword,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: Constant
                                                            .CONTAINER_SIZE_10,
                                                        horizontal: Constant
                                                            .CONTAINER_SIZE_10),
                                                hintText: "Enter Text",
                                                hintStyle:
                                                    AppStyles.customTextStyle(
                                                  context,
                                                  const Color(0xFFC6C6C6),
                                                  Constant.FONT_WEIGHT_400,
                                                  Constant.CONTAINER_SIZE_14,
                                                ),
                                                filled: true,
                                                fillColor:
                                                    Constant.WHITE_SECONDARY,
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius
                                                      .circular(Constant
                                                          .CONTAINER_SIZE_10),
                                                  borderSide: const BorderSide(
                                                    color: Constant
                                                        .BLACK_SECONDARY,
                                                    width: 0.3,
                                                  ),
                                                ),

                                                // Focused Border (When clicked)
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius: BorderRadius
                                                      .circular(Constant
                                                          .CONTAINER_SIZE_10),
                                                  borderSide: const BorderSide(
                                                    color:
                                                        Constant.GREEN_PRIMARY,
                                                    width: 1.5,
                                                  ),
                                                ),

                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius: BorderRadius
                                                      .circular(Constant
                                                          .CONTAINER_SIZE_10),
                                                  borderSide: const BorderSide(
                                                    color: Constant
                                                        .BLACK_SECONDARY,
                                                    width: 0.2,
                                                  ),
                                                ),

                                                // Error Border
                                                errorBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius
                                                      .circular(Constant
                                                          .CONTAINER_SIZE_10),
                                                  borderSide: const BorderSide(
                                                    color: Constant.RED_PRIMARY,
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(
                                height: Constant.CONTAINER_SIZE_10,
                              ),
                              Container(
                                decoration:
                                    AppStyles.listCardContainerDecoration(
                                        context),
                                // color: Constant.WHITE_PRIMARY,
                                child: Column(
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                            Constant.CONTAINER_SIZE_12),
                                        child: Text(
                                          StringsUtil.REMARKS_TEXT,
                                          style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_600,
                                              Constant.CONTAINER_SIZE_20),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(Constant.SIZE_08),
                                      child: TextField(
                                        controller: _remarkController,
                                        maxLines: Constant.MAX_LINE_3,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.deny(
                                              StringsUtil.EMOJI_DENY_REGEX)
                                        ],
                                        textInputAction: TextInputAction.done,
                                        keyboardType:
                                            TextInputType.visiblePassword,
                                        maxLength: 500,
                                        decoration: InputDecoration(
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical:
                                                  Constant.CONTAINER_SIZE_10,
                                              horizontal:
                                                  Constant.CONTAINER_SIZE_10),
                                          hintText: StringsUtil.ENTER_TEXT,
                                          hintStyle: AppStyles.customTextStyle(
                                            context,
                                            const Color(0xFFC6C6C6),
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                          filled: true,
                                          fillColor: Constant.WHITE_PRIMARY,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.CONTAINER_SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.BLACK_SECONDARY,
                                              width: 0.3,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.CONTAINER_SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.GREEN_PRIMARY,
                                              width: 1.5,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.CONTAINER_SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.BLACK_SECONDARY,
                                              width: 0.2,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.CONTAINER_SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.RED_PRIMARY,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: Constant.CONTAINER_SIZE_10,
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                  child: Text(
                    err.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading) SizedBox(child: Center(child: ColorLoader3())),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_80,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // NavUtil.onBackPressed(context);
                    FocusScope.of(context).unfocus();

                    creditDetailsAsync.when(
                      data: (data) async {
                        if (data == null || data.first.vehicleDetails == null) {
                          return;
                        }

                        // Creating requestData from vehicleDetails
                        List<Map<String, dynamic>> requestData =
                            data.first.vehicleDetails!.map((request) {
                          return {
                            "creditId": request.creditId,
                          };
                        }).toList();

                        showRejectionBottomSheet(
                            context, widget.id, requestData);
                        // Preparing API parameters
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Center(child: Text("$err")),
                    );
                  },
                  style: AppStyles.errorOutlineButtonStyle(),
                  child: Text(
                    StringsUtil.REJECT,
                    style: AppStyles.customTextStyle(
                        context, Constant.RED_PRIMARY, FontWeight.w500, 16),
                  ),
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize:
                        Size(double.infinity, Constant.CONTAINER_SIZE_50),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    ),
                  ),
                  onPressed: () async {
                    FocusScope.of(context).unfocus();

                    final data = creditDetailsAsync.valueOrNull;
                    if (data == null || data.first.vehicleDetails == null)
                      return;

                    // ❗ Validate all quantities
                    for (final request in data.first.vehicleDetails!) {
                      final quantityText =
                          quantityControllers[request.creditId]?.text ?? '0';
                      final quantity = int.tryParse(quantityText) ?? 0;

                      if (quantity <= 0) {
                        Utils.showToasts(
                          "Please enter a valid quantity for all items.",
                          context,
                          ToastGravity.CENTER,
                        );
                        return; // Stop further execution
                      }
                    }

                    // ✅ All quantities valid, show confirmation dialog
                    Utils.showCustomDialogueBox(
                      context: context,
                      title: "Confirm Approval?",
                      message:
                          "Are you sure you want to approve this? This action cannot be undone.",
                      onConfirm: () {
                        setState(() {
                          _isLoading = true;
                        });

                        creditDetailsAsync.when(
                          data: (data) async {
                            if (data == null ||
                                data.first.vehicleDetails == null) return;

                            List<Map<String, dynamic>> requestData =
                                data.first.vehicleDetails!.map((request) {
                              return {
                                "creditId": request.creditId,
                                "vehicleId": request.vehicleId,
                                "approveLitres": int.tryParse(
                                        quantityControllers[request.creditId]
                                                ?.text ??
                                            '0') ??
                                    0,
                              };
                            }).toList();

                            final params = {
                              'jsonData': requestData,
                              'url':
                                  "${NetworkUrl.creditApproveUrl}?customerId=${widget.id}&approve=true&approverId=21",
                            };

                            Utils.printLog("Json Params: $params");

                            final responseData = await ref.read(
                                approveCreditRequestProvider(params).future);

                            if (responseData != null) {
                              String? message =
                                  responseData.message?.isNotEmpty == true
                                      ? responseData.message
                                      : responseData.error;

                              Utils.printLog("Final Message: $message");

                              if (message != null && message.isNotEmpty) {
                                setState(() {
                                  _isLoading = false;
                                });

                                NavUtil.onBackPressed(context);
                                ref.invalidate(getCreditApprovalListProvider);
                                ref.invalidate(
                                    getCreditAndSalaryApprovalListProvider);
                                ref.invalidate(
                                    getApproved_request_list_Provider);

                                Utils.showToasts(
                                    message, context, ToastGravity.CENTER);
                              }

                              ref.invalidate(getShiftLitProvider);

                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                            }
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Center(child: Text("$err")),
                        );
                      },
                    );
                  },
                  child: Text(
                    StringsUtil.APPROVED_TEXT,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  showRejectionBottomSheet(BuildContext context, int id, requestData) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_16)),
      ),
      builder: (context) {
        return RejectedApprovalBottomSheet(id: id, requestData: requestData);
      },
    );
  }

  Widget buildRowsKeyValue(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(value.toString(),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ),
        ],
      ),
    );
  }
}
