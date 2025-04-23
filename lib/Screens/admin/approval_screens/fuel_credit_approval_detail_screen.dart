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
import 'package:intl/intl.dart';

class FuelCreditApprovalDetailScreen extends ConsumerStatefulWidget {
  final int id;
  final String date;

  const FuelCreditApprovalDetailScreen({
    required this.id,
    required this.date,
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
  Map<String, TextEditingController> quantityControllers = {};
  Map<String, List<String>> vehicleImages = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Utils.printLog(" Selected Credit Id ${widget.id}");
  }

  String? selectedVehicle;

  String _formatApiDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'partUrl': "efuel/getcreditdetails?",
      "createdDate": _formatApiDate(widget.date),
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
            NavUtil.onBackPressed(context);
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
                                      request.creditId.toString(),
                                      () => TextEditingController());
                                  return Container(
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 8),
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
                                          // buildRowsKeyValue(
                                          //     "Request Litres ",
                                          //     request.requestedLitres
                                          //         .toString()),
                                          buildRowsKeyValue(
                                            "Request Litres",
                                            request.price == 0.0
                                                ? "Full Tank"
                                                : request.requestedLitres
                                                    .toString(),
                                          ),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          if (request.price.toString() != "0.0")
                                            buildRowsKeyValue("Amount ",
                                                request.price.toString()),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          if (request.price.toString() != "0.0")
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 16),
                                              child: Align(
                                                alignment: Alignment.topLeft,
                                                child: Text("Approve Liters*",
                                                    style: AppStyles.customTextStyle(
                                                        context,
                                                        Constant
                                                            .BLACK_SECONDARY,
                                                        FontWeight.w400,
                                                        Constant
                                                            .CONTAINER_SIZE_16)),
                                              ),
                                            ),
                                          if (request.price.toString() != "0.0")
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: TextField(
                                                controller: quantityControllers[
                                                    request.creditId
                                                        .toString()],
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                  FilteringTextInputFormatter
                                                      .deny(StringsUtil
                                                          .EMOJI_DENY_REGEX)
                                                ],
                                                style:
                                                    AppStyles.customTextStyle(
                                                  context,
                                                  Constant.BLACK_PRIMARY,
                                                  Constant.FONT_WEIGHT_400,
                                                  Constant.CONTAINER_SIZE_14,
                                                ),
                                                keyboardType: TextInputType
                                                    .visiblePassword,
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
                                                    borderSide:
                                                        const BorderSide(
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
                                                    borderSide:
                                                        const BorderSide(
                                                      color: Constant
                                                          .GREEN_PRIMARY,
                                                      width: 1.5,
                                                    ),
                                                  ),

                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                    borderRadius: BorderRadius
                                                        .circular(Constant
                                                            .CONTAINER_SIZE_10),
                                                    borderSide:
                                                        const BorderSide(
                                                      color: Constant
                                                          .BLACK_SECONDARY,
                                                      width: 0.2,
                                                    ),
                                                  ),

                                                  // Error Border
                                                  errorBorder:
                                                      OutlineInputBorder(
                                                    borderRadius: BorderRadius
                                                        .circular(Constant
                                                            .CONTAINER_SIZE_10),
                                                    borderSide:
                                                        const BorderSide(
                                                      color:
                                                          Constant.RED_PRIMARY,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                                onChanged: (value) {
                                                  setState(() {
                                                    final requested = request
                                                            .requestedLitres ??
                                                        0.0;

                                                    final approved =
                                                        double.tryParse(
                                                                value.trim()) ??
                                                            0;
                                                    if (approved > requested) {
                                                      Utils.showToasts(
                                                        "Approved Litres must be less than Requested Litres",
                                                        context,
                                                        ToastGravity.CENTER,
                                                      );
                                                      quantityControllers[
                                                              request.creditId
                                                                  .toString()]!
                                                          .clear();
                                                    }
                                                  });
                                                },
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
                                          FilteringTextInputFormatter
                                              .digitsOnly,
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
                    if (data == null || data.first.vehicleDetails == null) {
                      return;
                    }

                    // for (final request in data.first.vehicleDetails!) {
                    //   final text =
                    //       quantityControllers[request.creditId.toString()]
                    //               ?.text ??
                    //           '';

                    //           request.price.toString() != "0.0"

                    //   final quantity = int.tryParse(text);

                    //   if (quantity == null || quantity < 0) {
                    //     Utils.showToasts(
                    //       "Please enter a valid liters for all items.",
                    //       context,
                    //       ToastGravity.CENTER,
                    //     );
                    //     return;
                    //   }
                    // }

                    for (final request in data.first.vehicleDetails!) {
                      // Skip validation if price is 0.0
                      if (request.price == 0.0) continue;

                      final text =
                          quantityControllers[request.creditId.toString()]
                                  ?.text ??
                              '';
                      final quantity = int.tryParse(text);

                      if (quantity == null || quantity <= 0) {
                        Utils.showToasts(
                          "Please enter a valid liters for all items.",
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
                                        quantityControllers[
                                                    request.creditId.toString()]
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
