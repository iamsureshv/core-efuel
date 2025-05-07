import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ViewApprovedCreditFuel extends ConsumerStatefulWidget {
  final String name;
  final String date;
  final String company;
  final int id;
  final String status;
  final List<int> creditIds;

  const ViewApprovedCreditFuel({
    required this.id,
    required this.name,
    required this.date,
    required this.company,
    required this.status,
    required this.creditIds,
    super.key,
  });

  @override
  ViewApprovedCreditFuelState createState() => ViewApprovedCreditFuelState();
}

class ViewApprovedCreditFuelState
    extends ConsumerState<ViewApprovedCreditFuel> {
  bool _isLoading = false;

  String? selectedVehicle;
  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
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
      'creditIds': widget.creditIds,
      'createdDate': _formatApiDate(widget.date),
      'partUrl': widget.status == "Approved"
          ? "efuel/getcreditdetailsafterapprove?"
          : "efuel/fuelcreditapproveddetails?",
      'creditReqType': "FUEL"
    });
    final creditDetials = ref.watch(getFuelCreditDetailsProvider(params));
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
            "Credit Approved Request",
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
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              creditDetials.when(
                data: (data) {
                  // if (data == null) {
                  //   return Center(
                  //     child: Text(
                  //       "No Data Available",
                  //       style: AppStyles.customTextStyle(
                  //         context,
                  //         Constant.BLACK_PRIMARY,
                  //         FontWeight.w500,
                  //         Constant.CONTAINER_SIZE_16,
                  //       ),
                  //     ),
                  //   );
                  // }

                  if (data == null || data.isEmpty) {
                    // ✅ SAFELY CHECK EMPTY LIST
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
                        padding: const EdgeInsets.all(8.0),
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
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatDate(data.first.createdDate!),
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      // const SizedBox(height: 10),
                      Container(
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        padding: const EdgeInsets.all(8.0),
                        width: double.infinity,
                        decoration: AppStyles.listCardHeaderContainerDecoration(
                            context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Amount",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                            const Text(":"),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  data.first.vehicleDetails!
                                      .map((e) => e.price)
                                      .reduce((a, b) => a! + b!)
                                      .toString(),
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              margin: EdgeInsets.all(5),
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
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18),
                                  ),
                                  children: [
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
                                    buildRowsKeyValue("Litres",
                                        item.requestedLitres.toString()),
                                    const SizedBox(
                                      height: 8,
                                    ),
                                    // GestureDetector(
                                    //   onTap: () {
                                    //     List<String> imageList = [
                                    //       item.driverPhoto!,
                                    //       item.receiptPhoto!
                                    //     ];

                                    //     showImagePopup(context, imageList);
                                    //   },
                                    //   child: Text(
                                    //     "View Photo",
                                    //     style: AppStyles.customTextStyle(
                                    //         context,
                                    //         Constant.GREEN_PRIMARY,
                                    //         Constant.FONT_WEIGHT_400,
                                    //         Constant.CONTAINER_SIZE_14),
                                    //   ),
                                    // ),
                                    const SizedBox(
                                      height: 8,
                                    ),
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
              if (_isLoading) SizedBox(child: ColorLoader3())
            ],
          ),
        ),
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
  // void showImagePopup(BuildContext context, List<String> images) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(10.0),
  //         ),
  //         child: Stack(
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               height: 300,
  //               child: Column(
  //                 children: [
  //                   Expanded(
  //                     child: CarouselSlider(
  //                       options: CarouselOptions(
  //                         height: 400, // Adjust based on your need
  //                         enlargeCenterPage: true,
  //                       ),
  //                       items: images.map((image) {
  //                         return Builder(
  //                           builder: (BuildContext context) {
  //                             return Padding(
  //                               padding: const EdgeInsets.all(10.0),
  //                               child: ClipRRect(
  //                                 borderRadius: BorderRadius.circular(10),
  //                                 child: image.isNotEmpty
  //                                     ? Image.memory(
  //                                         base64Decode(image),
  //                                         width: double.infinity,
  //                                         fit: BoxFit.cover,
  //                                         errorBuilder:
  //                                             (context, error, stackTrace) {
  //                                           return Container(
  //                                             color: Colors.grey[200],
  //                                             child: const Center(
  //                                               child: Icon(
  //                                                 Icons.broken_image,
  //                                                 color: Colors.grey,
  //                                                 size: 50,
  //                                               ),
  //                                             ),
  //                                           );
  //                                         },
  //                                       )
  //                                     : Image.asset(
  //                                         'assets/no_image.jpg', // Replace with your placeholder image
  //                                         fit: BoxFit.cover,
  //                                       ),
  //                               ),
  //                             );
  //                           },
  //                         );
  //                       }).toList(),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             Positioned(
  //               top: 10,
  //               right: 10,
  //               child: GestureDetector(
  //                 onTap: () {
  //                   Navigator.pop(context);
  //                 },
  //                 child: const Icon(Icons.close, size: 30),
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
  // void showImagePopup(BuildContext context, var profile, var driverPhoto) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape:
  //             RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
  //         child: Stack(
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               height: Constant.CONATAINER_SIZE_400,
  //               color: Constant.transparent,
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   Expanded(
  //                     child: GestureDetector(
  //                       onTap: () {},
  //                       child: Center(
  //                         child: Padding(
  //                           padding: EdgeInsets.only(
  //                               left: Constant.CONTAINER_SIZE_20,
  //                               top: Constant.CONTAINER_SIZE_40,
  //                               bottom: Constant.CONTAINER_SIZE_20,
  //                               right: Constant.CONTAINER_SIZE_20),
  //                           child: Container(
  //                             height: double.infinity,
  //                             width: double.infinity,
  //                             child: ClipRRect(
  //                                 borderRadius:
  //                                     BorderRadius.circular(Constant.SIZE_10),
  //                                 child: (profile != null && profile.isNotEmpty)
  //                                     ? Image.memory(
  //                                         base64Decode(profile),
  //                                         fit: BoxFit.cover,
  //                                         errorBuilder:
  //                                             (context, error, stackTrace) {
  //                                           return Container(
  //                                             color: Colors.grey[200],
  //                                             child: const Center(
  //                                               child: Icon(
  //                                                 Icons.broken_image,
  //                                                 color: Colors.grey,
  //                                                 size: 50,
  //                                               ),
  //                                             ),
  //                                           );
  //                                         },
  //                                       )
  //                                     : Image.asset(
  //                                         ImageAndSvgUtils.NO_IMAGE_JPG,
  //                                         fit: BoxFit.cover,
  //                                       )),
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             Positioned(
  //               top: Constant.SIZE_07,
  //               right: Constant.SIZE_05,
  //               child: GestureDetector(
  //                 onTap: () {
  //                   Navigator.pop(context);
  //                 },
  //                 child: const Icon(Icons.close),
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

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
          const Text(":"),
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
