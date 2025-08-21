import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/non_fuel_credit_request_screen.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class CreditPendingApproval extends ConsumerStatefulWidget {
  final int id;
  final int creditId;
  final String name;
  final String date;
  final String company;

  const CreditPendingApproval({
    required this.id,
    required this.creditId,
    required this.name,
    required this.date,
    required this.company,
    super.key,
  });
  @override
  CreditPendingApprovalState createState() => CreditPendingApprovalState();
}

class CreditPendingApprovalState extends ConsumerState<CreditPendingApproval> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Utils.printLog("${widget.name}  ${widget.date}");
  }

  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd/MM/yyyy HH:mm").parse(date);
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
      'name': '',
      'createdDate': _formatApiDate(widget.date),
      'partUrl': "efuel/credit/getcreditdetails?",
      'creditReqType': "NON_FUEL"
    });
    final productDetials = ref.watch(getNonFuelCreditDetailsProvider(params));
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: "Credit Pending Approval",
          backgroundColor: Constant.WHITE_SECONDARY,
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
                Utils.showCustomDialogueBox(
                    context: context,
                    title: "Confirm Deletion?",
                    message:
                        "Are you sure you want to delete this? This action cannot be undone.",
                    onConfirm: () {
                      Utils.printLog("Delete button clicked");

                      productDetials.when(
                        data: (data) async {
                          if (data == null ||
                              data.first.productDetails == null) {
                            return;
                          }
                          Utils.printLog("Credit List $data");
                          // Creating requestData from vehicleDetails
                          List<Map<String, dynamic>> requestData =
                              data.first.productDetails!.map((request) {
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
                                  ref.invalidate(getCreditListProvider);
                                });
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
                    });
              },
            ),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              Center(
                child: productDetials.when(
                  data: (data) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name??"",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_24),
                          ),
                           Text(
                            data.first.createdBy??"",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          Text(
                            _formatDate(widget.date).split(' ').first,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          const SizedBox(height: 16),
                          _buildTotalAmountCard(
                              calculatePrice(data.first.productDetails!)),
                          const SizedBox(height: 16),
                          _buildVehicleDetailsCard(data),
                          const SizedBox(height: 8),
                          Expanded(child: _buildLubricantsList(data)),
                        ],
                      ),
                    );
                  },
                  loading: () => Center(child: ColorLoader3()),
                  error: (err, stack) => Center(child: Text("$err")),
                ),
              ),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SizedBox(
                    child: Center(
                      child: ColorLoader3(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(0),
          // color:
          decoration: BoxDecoration(
            color: Constant.WHITE_SECONDARY,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: 5,
                offset: Offset(0, -3),
              ),
            ],
          ),

          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 16, vertical: Constant.SIZE_10),
            child: ElevatedButton(
              onPressed: () {
                productDetials.when(
                  data: (data) {
                    ref
                        .read(selectedPendingNonFuelCreditProvider.notifier)
                        .state = data;

                    NavUtil.navigateToPushScreen(
                        context,
                        NonFuelCreditRequestScreen(
                          isEdit: true,
                          customerID: widget.id,
                          customerName: widget.name,
                        ));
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
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent, // Removes background color
                shadowColor: Colors.transparent, // Removes elevation shadow
                foregroundColor: Colors.transparent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(
                    color: Constant.GREEN_PRIMARY,
                    width: 1.0,
                  ),
                ),
              ),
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
        ),
      ),
    );
  }

  double calculatePrice(List<ProductDetails> products) {
    double total = 0.0;

    for (var product in products) {
      total += product.price ?? 0;
    }

    return total;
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

  Widget _buildVehicleDetailsCard(data) {
    final List<ViewNonFuelCreditPendingApprovalModel> driver = data;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Vehicle Details",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          SizedBox(
            height: Constant.SIZE_10,
          ),
          _buildDetailRow("Driver Full Name", driver.first.driverName ?? ""),
          const DividerWidget(),
          _buildDetailRow("Vehicle Number", driver.first.vehicleNumber ?? ""),
        ],
      ),
    );
  }

  Widget _buildLubricantsList(productList) {
    List<ViewNonFuelCreditPendingApprovalModel> productLists = productList;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView.builder(
        itemCount: productLists.first.productDetails?.length ?? 0,
        itemBuilder: (context, index) {
          if (productLists.first.productDetails == null ||
              index >= productLists.first.productDetails!.length) {
            return const SizedBox();
          }
          final item = productLists.first.productDetails![index];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Container(
              decoration: AppStyles.cardContainerDecoration(context),
              child: ListTile(
                title: Column(
                  children: [
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.productCategory ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_18),
                        )),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.productName ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  item.productType ?? "",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                ),
                trailing: Text(
                  item.requestedQuantity.toString() ?? "",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          );
        },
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
              child: Text(title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14))),
          Text(":",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
