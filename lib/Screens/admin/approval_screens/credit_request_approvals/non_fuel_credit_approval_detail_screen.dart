import 'dart:convert';

import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/reject_approval_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_customer_transaction.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class NonFuelCreditApprovalDetailScreen extends ConsumerStatefulWidget {
  final int id;
  final String date;
  final int loginUserId;

  const NonFuelCreditApprovalDetailScreen({
    required this.id,
    required this.date,
    required this.loginUserId,
    super.key,
  });

  NonFuelApprovedRequestFuelDetailsState createState() =>
      NonFuelApprovedRequestFuelDetailsState();
}

class NonFuelApprovedRequestFuelDetailsState
    extends ConsumerState<NonFuelCreditApprovalDetailScreen> {
  bool formValid = false;
  // Text controllers for input fields
  final TextEditingController _remarkController = TextEditingController();
  Map<String, TextEditingController> quantityControllers = {};
  Map<String, List<String>> vehicleImages = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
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

  Widget _buildVehicleCard(String driverName, String vehicleNumber) {
    return Container(
      width: double.infinity,
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCardTitle('Vehicle Details'),
            const SizedBox(height: 10),
            _buildDetailRow('Driver Full Name', driverName ?? "-"),
            const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
            _buildDetailRow('Vehicle Number', vehicleNumber ?? "-"),
          ],
        ),
      ),
    );
  }

  Widget _buildCardTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard(double totalAmount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.GREEN_SECONDARY,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text("Total Amount:",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16))),
          Text(":",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                totalAmount.toString(),
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 6),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'name': '',
      'partUrl': "efuel/credit/getcreditdetails?",
      'createdDate': _formatApiDate(widget.date),
      'creditReqType': "NON_FUEL"
    });

    final creditDetailsAsync =
        ref.watch(getNonFuelCreditDetailsProvider(params));
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: CustomAppBar(
        title: "Credit Approval",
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
                              ],
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () => NavUtil.navigateToPushScreen(
                                    context,
                                    TransactionDetailsScreen(
                                      idViewOnly: true,
                                      customerId: data.first.customerId ?? 0,
                                      customerName:
                                          data.first.customerName ?? "",
                                    )),
                                child: Text(StringsUtil.VIEW_DETAILS,
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.GREEN_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_14)),
                              ),
                              SizedBox(height: Constant.SIZE_05),
                              Text(
                                Utils.toSlashDateFormat(
                                    data.first.createdDate ?? ""),
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_SECONDARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_16),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: Constant.SIZE_10),
                      _buildTotalAmountCard(data.first.totalAmount ?? 0.0),
                      SizedBox(height: Constant.SIZE_10),
                      _buildVehicleCard(
                        data.first.driverName ?? '',
                        data.first.vehicleNumber ?? '',
                      ),
                      SizedBox(height: Constant.SIZE_08),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                key: Key(selectedVehicle.toString()),
                                itemCount: data.first.productDetails!.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  var request =
                                      data.first.productDetails![index];
                                  quantityControllers.putIfAbsent(
                                      request.creditId.toString(),
                                      () => TextEditingController());
                                  return Container(
                                    decoration:
                                        AppStyles.cardContainerDecoration(
                                            context),
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                          dividerColor: Constant.transparent),
                                      child: ExpansionTile(
                                        tilePadding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        childrenPadding:
                                            const EdgeInsets.all(0),
                                        key: Key(request.productName ?? ""),
                                        initiallyExpanded: selectedVehicle ==
                                            request.productName,
                                        onExpansionChanged: (isExpanded) {
                                          setState(() {
                                            selectedVehicle = isExpanded
                                                ? request.productName
                                                : null;
                                          });
                                        },
                                        title: Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: Constant.SIZE_00),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                "${index + 1}. ${request.productCategory}",
                                                style:
                                                    AppStyles.customTextStyle(
                                                        context,
                                                        Constant.BLACK_PRIMARY,
                                                        FontWeight.w500,
                                                        Constant
                                                            .CONTAINER_SIZE_18),
                                              ),
                                            ],
                                          ),
                                        ),
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16.0),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                " ${request.productType}",
                                                style:
                                                    AppStyles.customTextStyle(
                                                        context,
                                                        Constant.BLACK_PRIMARY,
                                                        FontWeight.w500,
                                                        Constant
                                                            .CONTAINER_SIZE_16),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16.0),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                " ${request.productName}",
                                                style:
                                                    AppStyles.customTextStyle(
                                                        context,
                                                        Constant.BLACK_PRIMARY,
                                                        FontWeight.w400,
                                                        Constant
                                                            .CONTAINER_SIZE_14),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: Constant.SIZE_10),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: DividerWidget(),
                                          ),
                                          SizedBox(height: Constant.SIZE_10),
                                          buildRowsKeyValue("UOM/Qty",
                                              request.requestedQuantity),
                                          SizedBox(height: Constant.SIZE_10),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: DividerWidget(),
                                          ),
                                          buildRowsKeyValue(
                                              "Product Amount", request.price,
                                              isICon: true),
                                          SizedBox(height: Constant.SIZE_10),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.0,
                                            ),
                                            child: DividerWidget(),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            child: CommonTextFieldWidget(
                                              header: "Approve UOM/ Qty*",
                                              placeholder:
                                                  StringsUtil.ENTER_NUMBER,
                                              errorText: null,
                                              controller: quantityControllers[
                                                      request.creditId
                                                          .toString()] ??
                                                  TextEditingController(),
                                              onChanged: (value) {
                                                setState(
                                                  () {
                                                    final requested = request
                                                            .requestedQuantity ??
                                                        0.0;

                                                    final approved =
                                                        double.tryParse(
                                                                value.trim()) ??
                                                            0;
                                                    if (approved > requested) {
                                                      Utils.showToasts(
                                                        "Approved quantity must be less than Requested quantity",
                                                        context,
                                                        ToastGravity.CENTER,
                                                      );
                                                      quantityControllers[
                                                              request.creditId
                                                                  .toString()
                                                                  .toString()]!
                                                          .clear();
                                                    }
                                                  },
                                                );
                                              },
                                              isTransparent: true,
                                              isDecimalEnable: true,
                                            ),
                                          ),
                                          SizedBox(
                                              height:
                                                  Constant.CONTAINER_SIZE_16),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: Constant.SIZE_08),
                              Container(
                                decoration:
                                    AppStyles.cardContainerDecoration(context),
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
                                              vertical: Constant.SIZE_10,
                                              horizontal: Constant.SIZE_10),
                                          hintText: StringsUtil.ENTER_TEXT,
                                          hintStyle: AppStyles.customTextStyle(
                                            context,
                                            Constant.GREYISH_BLUE,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                          filled: true,
                                          fillColor: Constant.WHITE_PRIMARY,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.BLACK_SECONDARY,
                                              width: 0.3,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.GREEN_PRIMARY,
                                              width: 1.5,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.BLACK_SECONDARY,
                                              width: 0.2,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Constant.SIZE_10),
                                            borderSide: const BorderSide(
                                              color: Constant.RED_PRIMARY,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: Constant.SIZE_10)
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
              loading: () => const Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.SIZE_10),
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
          if (_isLoading) const SizedBox(child: Center(child: ColorLoader3())),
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
                    FocusScope.of(context).requestFocus(FocusNode());

                    creditDetailsAsync.when(
                      data: (data) async {
                        if (data == null || data.first.productDetails == null) {
                          return;
                        }

                        // Creating requestData from vehicleDetails
                        List<Map<String, dynamic>> requestData =
                            data.first.productDetails!.map((request) {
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
              SizedBox(width: Constant.SIZE_10),
              Expanded(
                child: ElevatedButton(
                  style: AppStyles.alertBoxButtonStyle(),
                  onPressed: () async {
                    FocusScope.of(context).requestFocus(FocusNode());

                    final data = creditDetailsAsync.valueOrNull;
                    if (data == null || data.first.productDetails == null) {
                      return;
                    }

                    for (final request in data.first.productDetails!) {
                      final quantityText =
                          quantityControllers[request.creditId.toString()]
                                  ?.text ??
                              '0';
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
                                  data.first.productDetails == null) return;

                              // Creating requestData from vehicleDetails
                              List<Map<String, dynamic>> requestData =
                                  data.first.productDetails!.map((request) {
                                return {
                                  "creditId": request.creditId,
                                  "productId": request.productId,
                                  "approveQuantity": int.tryParse(
                                          quantityControllers[request.creditId
                                                      .toString()]
                                                  ?.text ??
                                              '0') ??
                                      0,
                                };
                              }).toList();

                              // Preparing API parameters
                              final params = {
                                'jsonData': requestData,
                                'url':
                                    "${NetworkUrl.creditApproveUrl}?customerId=${widget.id}&approve=true&approverId=${widget.loginUserId}",
                              };

                              Utils.printLog("Json Params: $params");

                              // Making API request
                              final responseData = await ref.read(
                                  approveCreditRequestProvider(params).future);

                              if (responseData != null) {
                                String? message =
                                    responseData.message?.isNotEmpty == true
                                        ? responseData.message
                                        : responseData.error;

                                Utils.printLog("Final Message: $message");

                                if (message != null && message.isNotEmpty) {
                                  // WidgetsBinding.instance
                                  //     .addPostFrameCallback((_) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                  // ignore: use_build_context_synchronously
                                  NavUtil.onBackPressed(context);
                                  ref.invalidate(
                                      getCreditAndSalaryApprovalListProvider);
                                  ref.invalidate(getApprovedRequestProvider);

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
                            loading: () => const Center(
                                child: CircularProgressIndicator()),
                            error: (err, stack) => Center(child: Text("$err")),
                          );
                        });
                  },
                  child: Text(StringsUtil.APPROVE_TEXT,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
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
        return RejectedApprovalBottomSheet(
          id: id,
          requestData: requestData,
          remarks: _remarkController.text.trim(),
        );
      },
    );
  }

  Widget buildRowsKeyValue(String label, dynamic value, {bool isICon = false}) {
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
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  (isICon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (isICon)
                      ? SizedBox(
                          width: 04,
                        )
                      : Container(),
                  Text(value.toString(),
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
