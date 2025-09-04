import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ViewApprovedNonFuelCreditApproval extends ConsumerStatefulWidget {
  final int id;
  final int creditId;
  final String name;
  final String createddate;
  final String approveddate;
  final String company;
  final List<int> creditIds;
  final String status;

  const ViewApprovedNonFuelCreditApproval({
    required this.id,
    required this.creditId,
    required this.name,
    required this.createddate,
    required this.approveddate,
    required this.company,
    required this.creditIds,
    required this.status,
    super.key,
  });
  @override
  CreditPendingApprovalState createState() => CreditPendingApprovalState();
}

class CreditPendingApprovalState
    extends ConsumerState<ViewApprovedNonFuelCreditApproval> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Utils.printLog("${widget.name}  ${widget.approveddate}");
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
      'creditIds': widget.creditIds,
      'name': widget.status,
      'partUrl': "efuel/credit/getcreditdetailsafterapprove?",
      'createdDate': _formatApiDate(widget.approveddate),
      'creditReqType': "NON_FUEL"
    });
    final productDetials = ref.watch(getNonFuelApprovalCreditDetails(params));
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.status == "Completed"
              ? "Givien Credits"
              : "Approved Credit Details",
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              NavUtil.onBackPressed(context);
            },
          ),
        ),
        body: Container(
          child: Stack(
            children: [
              Center(
                child: productDetials.when(
                  data: (data) {
                    final String totalAmount = data.first.productDetails!
                        .map((e) => e.price)
                        .reduce((a, b) => a! + b!)
                        .toString();
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_24),
                          ),
                          Text(
                            data.first.createdBy ?? "",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          Text(
                            Utils.toSlashDateFormat(widget.approveddate ?? ""),
                            // _formatDate(widget.approveddate).split(' ').first,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          const SizedBox(height: 16),
                          _buildTotalAmountCard(totalAmount),
                          const SizedBox(height: 16),
                          _buildVehicleDetailsCard(data),
                          const SizedBox(height: 16),
                          Expanded(child: _buildLubricantsList(data)),
                        ],
                      ),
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
              ),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SizedBox(child: Center(child: ColorLoader3())),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard(String amount) {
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
                // "1000",
                "₹ ${amount}",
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
            "Vechicle Details",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          _buildDetailRow("Driver Full Name", driver.first.driverName ?? ""),
          _buildDetailRow("Vehicle Number", driver.first.vehicleNumber ?? ""),
          const SizedBox(
            height: 8,
          ),
          if (widget.status == "Completed")
            Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  List<String> imageList = [
                    driver.first.driverPhoto ?? "",
                    driver.first.receiptPhoto ?? "",
                  ];

                  NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(imageUrls: imageList),
                  );

                  // Utils.printLog("driver Photo : ${driver.first.driverPhoto}  reciept number : ${  driver.first.receiptPhoto }");
                  //       List<String> imageList = [
                  //         driver.first.driverPhoto ?? "",

                  //       ];
                  //  String      driverImage= driver.first.driverPhoto ?? "";

                  //       NavUtil.navigateToPushScreen(
                  //           context, ImagePreviewPage(imageUrls: [driverImage]));
                },
                child: Text(
                  "View Photo",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
            ),
          const SizedBox(
            height: 8,
          ),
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
