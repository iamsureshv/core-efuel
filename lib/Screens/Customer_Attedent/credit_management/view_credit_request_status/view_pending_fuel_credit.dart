import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/fuel_credit_request_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class CreditPendingApprovedFuel extends ConsumerStatefulWidget {
  final String name;
  final String date;
  final String company;
  final int id;
  final int creditId;

  const CreditPendingApprovedFuel({
    required this.id,
    required this.creditId,
    required this.name,
    required this.date,
    required this.company,
    super.key,
  });

  @override
  CreditPendingApprovedFuelState createState() =>
      CreditPendingApprovedFuelState();
}

class CreditPendingApprovedFuelState
    extends ConsumerState<CreditPendingApprovedFuel> {
  bool _isLoading = false;

  String? selectedVehicle;
  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("ddd/MM/yyyy HH:mm").parse(date);
      return DateFormat("dd/MM/yyyy").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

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
      'creditId': '',
      'createdDate': _formatApiDate(widget.date),
      'partUrl': "efuel/credit/getcreditdetails?",
      'creditReqType': "FUEL"
    });

    final creditDetials =
        ref.watch(getApprovalFuelCreditDetailsProvider(params));
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Credit Pending Approval",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              NavUtil.onBackPressed(context);
            },
          ),
          actions: [
            IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
              onPressed: () {
                creditDetials.when(
                  data: (data) {
                    if (data == null || data.isEmpty) {
                      return Utils.showToasts("No credits available for delete",
                          context, ToastGravity.CENTER);
                    }
                    return Utils.showCustomDialogueBox(
                      context: context,
                      title: "Confirm Deletion?",
                      message:
                          "Are you sure you want to delete this? This action cannot be undone.",
                      onConfirm: () async {
                        Utils.printLog("Delete button clicked");

                        creditDetials.when(
                          data: (data) async {
                            if (data == null ||
                                data.first.vehicleDetails == null) {
                              return;
                            }
                            Utils.printLog("Credit List $data");
                            List<Map<String, dynamic>> requestData =
                                data.first.vehicleDetails!.map((request) {
                              return {
                                "creditId": request.creditId,
                              };
                            }).toList();

                            try {
                              setState(() {
                                _isLoading = true;
                              });
                              final params = {
                                'selectedId': widget.id,
                                'requestData': requestData,
                              };
                              Utils.printLog("Json Params $params");

                              final responseData = await ref.read(
                                  deletePendingApprovalProvider(params).future);

                              if (responseData != null) {
                                String? message =
                                    responseData.message?.isNotEmpty == true
                                        ? responseData.message
                                        : responseData.error;

                                Utils.printLog("Final Message: $message");

                                if (message != null && message.isNotEmpty) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    Utils.showToasts(
                                        message, context, ToastGravity.CENTER);
                                  });
                                  ref.invalidate(getCreditListProvider);
                                }

                                if (mounted) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                                // ignore: use_build_context_synchronously
                                NavUtil.onBackPressed(context);
                              } else {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                            } catch (e) {
                              setState(() {
                                _isLoading = false;
                              });
                              Utils.printLog(
                                  'Error in Deletion button onPressed: $e');
                            }
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Center(child: Text("$err")),
                        );
                      },
                    );
                  },
                  loading: () => Center(child: ColorLoader3()),
                  error: (err, stack) => Center(
                    child: Text(
                      "$err",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              creditDetials.when(
                data: (data) {
                  if (data == null || data.isEmpty) {
                    return Center(
                      child: Text(
                        "No Data Available",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            data.first.customerName ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_24,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            data.first.createdBy ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Utils.toSlashDateFormat(
                                data.first.createdDate ?? ""),
                            // _formatDate(data.first.createdDate??"").split(' ').first,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: data.first.vehicleDetails?.length ?? 0,
                          itemBuilder: (context, index) {
                            if (data.first.vehicleDetails == null ||
                                index >= data.first.vehicleDetails!.length) {
                              return const SizedBox();
                            }
                            final item = data.first.vehicleDetails![index];
                            return Container(
                              decoration:
                                  AppStyles.cardContainerDecoration(context),
                              margin: const EdgeInsets.all(5),
                              child: Theme(
                                data: Theme.of(context)
                                    .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  key: Key(
                                      item.vehicleNumber ?? index.toString()),
                                  initiallyExpanded: (index <
                                          data.first.vehicleDetails!.length) &&
                                      (selectedVehicle ==
                                          data.first.vehicleDetails![index]
                                              .toString()),
                                  onExpansionChanged: (isExpanded) {
                                    setState(() {
                                      selectedVehicle = isExpanded
                                          ? data.first.vehicleDetails![index]
                                              .toString()
                                          : null;
                                    });
                                  },
                                  title: Text(
                                    "${index + 1}. ${item.vehicleNumber?.trim().isNotEmpty == true ? item.vehicleNumber : item.recipientName}",

                                    // "${index + 1}. ${item.vehicleNumber}",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18),
                                  ),
                                  children: [
                                    buildRowsKeyValue(
                                        item.driverName?.trim().isNotEmpty ==
                                                true
                                            ? "Driver Full Name"
                                            : "Recipient Name",
                                        item.driverName?.trim().isNotEmpty ==
                                                true
                                            ? item.driverName
                                            : item.recipientName),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Divider(),
                                    ),
                                    buildRowsKeyValue(
                                        "Fuel Type", item.fuelType),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Divider(),
                                    ),
                                    buildRowsKeyValue(
                                        "Fill Type", item.fillType),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Divider(),
                                    ),
                                    buildRowsKeyValue(
                                      "Litres",
                                      item.price == 0.0
                                          ? "Full Tank"
                                          : item.requestedLitres.toString(),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Divider(),
                                    ),
                                    buildRowsKeyValue(
                                        "Amount", item.price.toString(),
                                        isIcon: true),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ]),
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (err, stack) => Center(
                    child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                )),
              ),
              if (_isLoading) Center(child: ColorLoader3())
            ],
          ),
        ),
        bottomNavigationBar: Container(
            decoration: BoxDecoration(
    color: Constant.WHITE_SECONDARY,
    borderRadius: BorderRadius.circular(0),
    boxShadow: [
      BoxShadow(
        color: Constant.BLACK_PRIMARY.withOpacity(0.1),
        spreadRadius: 3,
        blurRadius: 8,
        offset: Offset(0, -4),
      ),
    ],
  ),
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16, vertical: Constant.SIZE_10),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      creditDetials.when(
                        data: (data) {
                          if (data == null || data.isEmpty) {
                            return Utils.showToasts(
                                "No credits available for update",
                                context,
                                ToastGravity.CENTER);
                          }
                          ref.read(selectedPendingCreditProvider.notifier).state =
                              data;
                          NavUtil.navigateToPushScreen(
                              context,
                              FuelCreditRequestScreen(
                                isEdit: true,
                                customerID: widget.id,
                                customerName: widget.name,
                              ));
                        },
                        loading: () => Center(child: ColorLoader3()),
                        error: (err, stack) => Center(child: Text("$err")),
                      );
                    },
                    style: AppStyles.outlineButtonStyle(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
                        SizedBox(width: Constant.SIZE_05),
                        Text("Edit",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildRowsKeyValue(String label, dynamic value, {bool isIcon = false}) {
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
                  (isIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : SizedBox(),
                  SizedBox(
                    width: 04,
                  ),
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
