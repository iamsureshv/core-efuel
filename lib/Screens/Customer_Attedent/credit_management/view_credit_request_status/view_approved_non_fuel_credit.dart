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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ViewApprovedNonFuelCreditApproval extends ConsumerStatefulWidget {
  final int id;
  final int creditId;
  final String name;
  final String date;
  final String company;
  final List<int> creditIds;
  final String status;

  const ViewApprovedNonFuelCreditApproval({
    required this.id,
    required this.creditId,
    required this.name,
    required this.date,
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
    Utils.printLog("${widget.name}  ${widget.date}");
  }

  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (e) {
      return date;
    }
  }
  // @override
  // void didChangeDependencies() {
  //   // TODO: implement didChangeDependencies
  //   super.didChangeDependencies();
  // }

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
      'partUrl': widget.status == "Approved"
          ? "efuel/getcreditdetailsafterapprove?"
          : "efuel/getcreditdetailsafterapprove?",
      'createdDate': _formatApiDate(widget.date),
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
        ),
        body: Container(
          child: Stack(
            children: [
              Center(
                child: productDetials.when(
                  data: (data) {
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
                            _formatDate(widget.date),
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          const SizedBox(height: 16),
                          _buildTotalAmountCard(),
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

  Widget _buildTotalAmountCard() {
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
                "1000",
                // "₹ ${creditData["totalAmount"] as String}",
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
                    driver.first.receiptPhoto ?? ""
                  ];

                  showImagePopup(context, imageList);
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

  /**
   * This method is used to show  profile image , 
   * */

  void showImagePopup(BuildContext context, List<String> images) {
    int _currentIndex = 0;
    CarouselSliderController _carouselController = CarouselSliderController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 300,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0, left: 8),
                            child: Text(
                              "TN-29-BP-8852",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: CarouselSlider(
                              carouselController: _carouselController,
                              options: CarouselOptions(
                                height: 300, // Adjust based on your need
                                enlargeCenterPage: true,
                                enableInfiniteScroll: false,
                                viewportFraction:
                                    1.0, // Ensures only one image is visible
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    _currentIndex = index;
                                  });
                                },
                              ),
                              items: images.map((image) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: image.isNotEmpty
                                        ? Image.memory(
                                            base64Decode(image),
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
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
                                            'assets/no_image.jpg',
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                        // Indicator Dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: images.asMap().entries.map((entry) {
                            return GestureDetector(
                              onTap: () =>
                                  _carouselController.animateToPage(entry.key),
                              child: Container(
                                width: 8.0,
                                height: 8.0,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 8.0, horizontal: 4.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentIndex == entry.key
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.grey,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Close button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.close, size: 30),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
              decoration: AppStyles.listCardContainerDecoration(context),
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
