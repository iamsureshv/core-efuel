import 'dart:convert';

import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selectImageProvider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class ViewDailySalesRegister extends ConsumerStatefulWidget {
  ViewDailySalesRegister({super.key, required this.salesDate});

  String salesDate;

  @override
  ConsumerState<ViewDailySalesRegister> createState() =>
      _ViewDailySalesRegisterState();
}

class _ViewDailySalesRegisterState
    extends ConsumerState<ViewDailySalesRegister> {
  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  String formatDateOnly(String dateTimeString) {
    try {
      final parts = dateTimeString.split(' ');
      if (parts.isNotEmpty) {
        return parts[0];
      }
      return dateTimeString;
    } catch (e) {
      return dateTimeString;
    }
  }

  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      "petrolPumpId": 2,
      "saleDate": _formatDate(widget.salesDate),
      "partUrl": NetworkUrl.viewDsrUrl,
    });

    final nonFuelSaleDetailsAsync =
        ref.watch(viewDailyRegisterProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Daily Sales Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              // ref.invalidate(fuelTypeImageProvider);
              // ref.invalidate(getTankAndStockProvider);
              // ref.invalidate(getMeterReadingProvider);
              // ref.invalidate(getDailySalesProvider);

              nonFuelSaleDetailsAsync.whenOrNull(data: (data) {
                if (data.isNotEmpty) {
                  NavUtil.navigateToPushScreen(
                    context,
                    CreateDailySalesRegister(isEdit: true, report: data),
                  );
                }
              });
            },
          )
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: nonFuelSaleDetailsAsync.when(
          data: (data) => _buildSalesRegisterContent(context, data),
          loading: () => Center(child: ColorLoader3()),
          error: (e, _) => Center(child: Text("Error: $e")),
        ),
      ),
    );
  }

  Widget _buildSalesRegisterContent(
    BuildContext context,
    List<dynamic> data,
  ) {
    final grouped = <String, List<Map<String, dynamic>>>{};

    for (var report in data) {
      for (var fuel in report.fuelTypes ?? []) {
        grouped.putIfAbsent(fuel.group, () => []).add({
          "id": report.id,
          "saleDate": report.saleDate,
          "createdBy": report.createdBy,
          "dailySalesReport": report.dailySalesReport,
          ...fuel.toJson(),
        });
      }
    }

    final groupKeys = grouped.keys.toList();

    return Column(
      children: [
        _buildHeader(grouped[groupKeys[selectedTabIndex]] ?? [], context),
        _buildTabs(groupKeys),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: grouped[groupKeys[selectedTabIndex]]!
                .map((item) => _buildTabContent(item, context))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(List<Map<String, dynamic>> items, BuildContext context) {
    final item = items.first;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDateOnly(item['saleDate'] ?? ''),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_24,
                ),
              ),
              Text(
                item['createdBy'] ?? '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ],
          ),
          // Right-aligned "View Photo" button
          TextButton(
            onPressed: () {
              final base64String = item["dailySalesReport"];
              if (base64String != null) {
                showImagePopup(context, base64String);
              } else {
                Utils.showToasts(
                  "No photo available",
                  context,
                  ToastGravity.CENTER,
                );
              }
            },
            child: Text(
              "View Photo",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(List<String> groupKeys) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: groupKeys.length,
        itemBuilder: (context, index) {
          final isSelected = selectedTabIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTabIndex = index),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                border: Border.all(
                  color: const Color(0xFFC6C6C6),
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Text(
                  groupKeys[index],
                  style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.WHITE_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent(Map<String, dynamic> item, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item['dipLists'] != null) _buildDipList(item['dipLists'], context),
        const SizedBox(height: 8),
        if (item['stockList'] != null)
          _buildStockList(item['stockList'], context),
        const SizedBox(height: 8),
        if (item['meterList'] != null)
          _buildMeterList(item['meterList'], context),
        const SizedBox(height: 8),
        if (item['salesList'] != null)
          _buildSalesList(item['salesList'], context),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDipList(List dipLists, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Dip List",
      children: dipLists.map<Widget>((dip) {
        return Column(
          children: [
            _buildKeyValueRow("Dip", dip['dip'].toString(), context),
            DividerWidget(),
            _buildKeyValueRow("Water Dip", dip['waterDip'].toString(), context),
            DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSalesList(List salesList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Sales List",
      children: salesList.map<Widget>((sale) {
        return Column(
          children: [
            _buildKeyValueRow("Testing Quantity",
                sale['testingQuantity'].toString(), context),
            DividerWidget(),
            _buildKeyValueRow("Sales", sale['todaysSales'].toString(), context),
            DividerWidget(),
            _buildKeyValueRow("Cumulative Sales",
                sale['cumulativeSales'].toString(), context),
            DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMeterList(List meterList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Meter List",
      children: meterList.map<Widget>((meter) {
        final dispensingUnitSNo = meter['dispensingUnitSNo'] ?? 'N/A';
        final nozzles = meter['nozzles'] as List<dynamic>? ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKeyValueRow(
                "Dispensing Unit SNo", dispensingUnitSNo.toString(), context),
            DividerWidget(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: nozzles.length,
              itemBuilder: (context, index) {
                final nozzle = nozzles[index];
                final nozzleNumber = nozzle['nozzle']?['nozzleNumber'] ?? 'N/A';
                final fuelType = nozzle['nozzle']?['fuelType'] ?? 'N/A';
                final openingReading =
                    nozzle['openingReading']?.toString() ?? 'N/A';
                final closingReading =
                    nozzle['closingReading']?.toString() ?? 'N/A';
                final saleVolume = nozzle['saleVolume']?.toString() ?? 'N/A';
                final saleAmount = nozzle['saleAmount']?.toString() ?? 'N/A';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildKeyValueRow(
                          "Nozzle", nozzleNumber.toString(), context),
                      DividerWidget(),
                      _buildKeyValueRow(
                          "Fuel Type", fuelType.toString(), context),
                      DividerWidget(),
                      _buildKeyValueRow("Opening Reading",
                          openingReading.toString(), context),
                      DividerWidget(),
                      _buildKeyValueRow("Closing Reading",
                          closingReading.toString(), context),
                      DividerWidget(),
                      _buildKeyValueRow(
                          "Sale Volume", saleVolume.toString(), context),
                      DividerWidget(),
                      _buildKeyValueRow(
                          "Sale Amount", saleAmount.toString(), context),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildStockList(List salesList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Stock List",
      children: salesList.map<Widget>((sale) {
        return Column(
          children: [
            _buildKeyValueRow(
                "Opening Stock", sale['openingStock'].toString(), context),
            DividerWidget(),
            _buildKeyValueRow("Receipt", sale['receipt'].toString(), context),
            DividerWidget(),
            _buildKeyValueRow(
                "Total Stock", sale['totalStock'].toString(), context),
            DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildCardSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: AppStyles.listCardContainerDecoration(context),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value, BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: Text(
              value,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /**
   * This method is used to show  profile image , 
   * */
  void showImagePopup(BuildContext context, var profile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: Constant.CONTAINER_SIZE_300,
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
                                left: Constant.CONTAINER_SIZE_20,
                                top: Constant.CONTAINER_SIZE_40,
                                bottom: Constant.CONTAINER_SIZE_20,
                                right: Constant.CONTAINER_SIZE_20),
                            child: Container(
                              height: double.infinity,
                              width: double.infinity,
                              child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(Constant.SIZE_10),
                                  child: (profile != null && profile.isNotEmpty)
                                      ? Image.memory(
                                          base64Decode(profile),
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
              ),
              Positioned(
                top: Constant.SIZE_07,
                right: Constant.SIZE_05,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
 

//   @override
//   Widget build(
//     BuildContext context,
//   ) {
//     var params = jsonEncode({
//       "petrolPumpId": 2,
//       "saleDate": _formatDate(widget.salesDate),
//       "partUrl": NetworkUrl.viewDsrUrl
//     });

//     final nonFuelSaleDetailsAsync =
//         ref.watch(viewDailyRegisterProvider(params));

//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Daily Sales Register Details",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () {
//             NavUtil.onBackPressed(context);
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () {
//               nonFuelSaleDetailsAsync.whenOrNull(data: (data) {
//                 var report = data.first;

//                 NavUtil.navigateToPushScreen(context,
//                     CreateDailySalesRegister(isEdit: true, report: report));
//               });
//             },
//             icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
//           ),
//         ],
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: nonFuelSaleDetailsAsync.when(
//           data: (data) {
//             final grouped = <String, List<Map<String, dynamic>>>{};

//             for (var report in data) {
//               for (var fuel in report.fuelTypes ?? []) {
//                 grouped.putIfAbsent(fuel.group, () => []).add({
//                   "id": report.id,
//                   "saleDate": report.saleDate,
//                   "createdBy": report.createdBy,
//                   "dailySalesReport": report.dailySalesReport,
//                   ...fuel.toJson(),
//                 });
//               }
//             }

//             final groupKeys = grouped.keys.toList();

//             return Column(
//               children: [
//                 Row(
//                   children: grouped[groupKeys[selectedTabIndex]]!.map((item) {
//                     return Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: Row(
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 formatDateOnly(item['saleDate'] ?? ''),
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.BLACK_PRIMARY,
//                                   Constant.FONT_WEIGHT_600,
//                                   Constant.CONTAINER_SIZE_24,
//                                 ),
//                               ),
//                               Text(
//                                 item['createdBy'] ?? '',
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.BLACK_SECONDARY,
//                                   Constant.FONT_WEIGHT_500,
//                                   Constant.CONTAINER_SIZE_18,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           Align(
//                             alignment: Alignment.topRight,
//                             child: TextButton(
//                               onPressed: () {
//                                 final base64String = item["dailySalesReport"];
//                                 if (base64String != null) {
//                                   showImagePopup(context, base64String);
//                                 } else {
//                                   Utils.showToasts("No photo available",
//                                       context, ToastGravity.CENTER);
//                                 }
//                               },
//                               child: Text(
//                                 "View Photo",
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.GREEN_PRIMARY,
//                                   Constant.FONT_WEIGHT_500,
//                                   Constant.CONTAINER_SIZE_14,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//                 ),
//                 SizedBox(
//                   height: 50,
//                   child: ListView.builder(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: groupKeys.length,
//                     itemBuilder: (context, index) {
//                       final isSelected = selectedTabIndex == index;
//                       return GestureDetector(
//                         onTap: () => setState(() => selectedTabIndex = index),
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                               horizontal: Constant.CONTAINER_SIZE_13,
//                               vertical: Constant.SIZE_08),
//                           decoration: BoxDecoration(
//                             color: isSelected
//                                 ? Constant.BLACK_PRIMARY
//                                 : Constant.transparent,
//                             borderRadius: BorderRadius.circular(
//                                 Constant.CONTAINER_SIZE_10),
//                             border: Border.all(
//                               color: const Color(0xFFC6C6C6),
//                               width: 0.5,
//                             ),
//                           ),
//                           margin: const EdgeInsets.symmetric(
//                               horizontal: 5, vertical: 6),
//                           child: Center(
//                             child: Text(
//                               groupKeys[index],
//                               style: TextStyle(
//                                 color: isSelected ? Colors.white : Colors.black,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),

//                 // Tab Content
//                 Expanded(
//                   child: ListView(
//                     padding: const EdgeInsets.all(16),
//                     children: grouped[groupKeys[selectedTabIndex]]!.map((item) {
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           if (item['dipLists'] != null)
//                             Container(
//                               width: double.infinity,
//                               decoration: AppStyles.listCardContainerDecoration(
//                                   context),
//                               padding: EdgeInsets.all(8),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     "Dip List",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_600,
//                                         Constant.CONTAINER_SIZE_20),
//                                   ),
//                                   const SizedBox(
//                                     height: 10,
//                                   ),
//                                   ...List.from(item['dipLists']).map((dip) =>
//                                       Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Row(
//                                             children: [
//                                               Expanded(
//                                                   child: Text("Dip",
//                                                       style: AppStyles.customTextStyle(
//                                                           context,
//                                                           Constant
//                                                               .BLACK_SECONDARY,
//                                                           FontWeight.w400,
//                                                           Constant
//                                                               .CONTAINER_SIZE_14))),
//                                               Text(":"),
//                                               Expanded(
//                                                   child: Align(
//                                                 alignment: Alignment.topRight,
//                                                 child: Text(" ${dip['dip']}",
//                                                     style: AppStyles
//                                                         .customTextStyle(
//                                                             context,
//                                                             Constant
//                                                                 .BLACK_PRIMARY,
//                                                             FontWeight.w500,
//                                                             Constant
//                                                                 .CONTAINER_SIZE_16)),
//                                               )),
//                                             ],
//                                           ),
//                                           DividerWidget(),
//                                           Row(
//                                             children: [
//                                               Expanded(
//                                                   child: Text("Water Dip",
//                                                       style: AppStyles.customTextStyle(
//                                                           context,
//                                                           Constant
//                                                               .BLACK_SECONDARY,
//                                                           FontWeight.w400,
//                                                           Constant
//                                                               .CONTAINER_SIZE_14))),
//                                               Text(":"),
//                                               Expanded(
//                                                   child: Align(
//                                                 alignment: Alignment.topRight,
//                                                 child: Text(
//                                                     " ${dip['waterDip']}",
//                                                     style: AppStyles
//                                                         .customTextStyle(
//                                                             context,
//                                                             Constant
//                                                                 .BLACK_PRIMARY,
//                                                             FontWeight.w500,
//                                                             Constant
//                                                                 .CONTAINER_SIZE_16)),
//                                               )),
//                                             ],
//                                           ),
//                                           DividerWidget(),
//                                         ],
//                                       )),
//                                 ],
//                               ),
//                             ),
//                           const SizedBox(height: 8),
//                           if (item['salesList'] != null)
//                             Container(
//                               width: double.infinity,
//                               decoration: AppStyles.listCardContainerDecoration(
//                                   context),
//                               padding: EdgeInsets.all(8),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     "Sales List",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_600,
//                                         Constant.CONTAINER_SIZE_20),
//                                   ),
//                                   SizedBox(
//                                     height: 10,
//                                   ),
//                                   ...List.from(item['salesList']).map(
//                                     (sale) => Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                                 child: Text("Testing Quantity",
//                                                     style: AppStyles.customTextStyle(
//                                                         context,
//                                                         Constant
//                                                             .BLACK_SECONDARY,
//                                                         FontWeight.w400,
//                                                         Constant
//                                                             .CONTAINER_SIZE_14))),
//                                             Text(":"),
//                                             Expanded(
//                                                 child: Align(
//                                               alignment: Alignment.topRight,
//                                               child: Text(
//                                                   " ${sale['testingQuantity']}",
//                                                   style: AppStyles.customTextStyle(
//                                                       context,
//                                                       Constant.BLACK_PRIMARY,
//                                                       FontWeight.w500,
//                                                       Constant
//                                                           .CONTAINER_SIZE_16)),
//                                             )),
//                                           ],
//                                         ),
//                                         DividerWidget(),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                                 child: Text("Sales",
//                                                     style: AppStyles.customTextStyle(
//                                                         context,
//                                                         Constant
//                                                             .BLACK_SECONDARY,
//                                                         FontWeight.w400,
//                                                         Constant
//                                                             .CONTAINER_SIZE_14))),
//                                             Text(":"),
//                                             Expanded(
//                                                 child: Align(
//                                               alignment: Alignment.topRight,
//                                               child: Text(
//                                                   " ${sale['todaysSales']}",
//                                                   style: AppStyles.customTextStyle(
//                                                       context,
//                                                       Constant.BLACK_PRIMARY,
//                                                       FontWeight.w500,
//                                                       Constant
//                                                           .CONTAINER_SIZE_16)),
//                                             )),
//                                           ],
//                                         ),
//                                         DividerWidget(),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                                 child: Text("Cumulative Sales",
//                                                     style: AppStyles.customTextStyle(
//                                                         context,
//                                                         Constant
//                                                             .BLACK_SECONDARY,
//                                                         FontWeight.w400,
//                                                         Constant
//                                                             .CONTAINER_SIZE_14))),
//                                             Text(":"),
//                                             Expanded(
//                                               child: Align(
//                                                 alignment: Alignment.topRight,
//                                                 child: Text(
//                                                     " ${sale['cumulativeSales']}",
//                                                     style: AppStyles
//                                                         .customTextStyle(
//                                                             context,
//                                                             Constant
//                                                                 .BLACK_PRIMARY,
//                                                             FontWeight.w500,
//                                                             Constant
//                                                                 .CONTAINER_SIZE_16)),
//                                               ),
//                                             ),
//                                             DividerWidget(),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           const SizedBox(height: 8),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ],
//             );
//           },
//           loading: () => const Center(child: CircularProgressIndicator()),
//           error: (err, _) => Center(child: Text("Error: $err")),
//         ),
//       ),
//     );
//   }


    // final nonFuelSaleDetailsAsync =
    //     ref.watch(viewDailyRegisterProvider(params));

  //   return Scaffold(
  //     appBar: CustomAppBar(
  //       title: "Daily Sales Register Details",
  //       backgroundColor: Constant.WHITE_SECONDARY,
  //       leading: IconButton(
  //         onPressed: () {
  //           NavUtil.onBackPressed(context);
  //         },
  //         icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
  //       ),
  //       actions: [
  //         IconButton(
  //           onPressed: () {
  //             nonFuelSaleDetailsAsync.whenOrNull(data: (data) {
  //               var report = data.first;

  //               NavUtil.navigateToPushScreen(context,
  //                   CreateDailySalesRegister(isEdit: true, report: report));
  //             });
  //           },
  //           icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
  //         ),
  //       ],
  //     ),
  //     body: Container(
  //       color: Constant.WHITE_SECONDARY,
  //       child: SingleChildScrollView(
  //         padding: const EdgeInsets.all(16),
  //         child: nonFuelSaleDetailsAsync.when(
  //           data: (data) {
  //             var report = data.first;

  //             return Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Text(
  //                             report.saleDate ?? "",
  //                             style: AppStyles.customTextStyle(
  //                               context,
  //                               Constant.BLACK_PRIMARY,
  //                               Constant.FONT_WEIGHT_600,
  //                               Constant.CONTAINER_SIZE_24,
  //                             ),
  //                           ),
  //                           Text(
  //                             report.createdBy ?? "",
  //                             style: AppStyles.customTextStyle(
  //                               context,
  //                               Constant.BLACK_SECONDARY,
  //                               Constant.FONT_WEIGHT_500,
  //                               Constant.CONTAINER_SIZE_18,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     TextButton(
  //                       onPressed: () {
  //                         // Show image in dialog
  //                         showDialog(
  //                           context: context,
  //                           builder: (_) => AlertDialog(
  //                             content: Image.memory(
  //                               base64Decode(
  //                                 report.dailySalesReport!.split(',').last,
  //                               ),
  //                             ),
  //                           ),
  //                         );
  //                       },
  //                       child: Text(
  //                         "View Photo",
  //                         style: AppStyles.customTextStyle(
  //                           context,
  //                           Constant.GREEN_PRIMARY,
  //                           Constant.FONT_WEIGHT_500,
  //                           Constant.CONTAINER_SIZE_14,
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 16),
  //                 ...report.fuelTypes!.map((fuel) {
  //                   return Padding(
  //                     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         if (fuel.dipLists != null &&
  //                             fuel.dipLists!.isNotEmpty)
  //                           _buildSectionCard(
  //                             title: "${fuel.group} - Dip List",
  //                             content: Column(
  //                               children: fuel.dipLists!.map((dip) {
  //                                 return Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     _buildKeyValueRow(
  //                                         "Dip", dip.dip.toString()),
  //                                     const DividerWidget(),
  //                                     _buildKeyValueRow(
  //                                         "Water Dip", dip.waterDip.toString()),
  //                                     const DividerWidget(),
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ),
  //                         SizedBox(height: 8),
  //                         if (fuel.stockList != null &&
  //                             fuel.stockList!.isNotEmpty)
  //                           _buildSectionCard(
  //                             title: "${fuel.group} - Stock List",
  //                             content: Column(
  //                               children: fuel.stockList!.map((stock) {
  //                                 return Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     _buildKeyValueRow("Opening Stock",
  //                                         stock.openingStock.toString()),
  //                                     const DividerWidget(),
  //                                     _buildKeyValueRow(
  //                                         "Receipt", stock.receipt.toString()),
  //                                     const DividerWidget(),
  //                                     _buildKeyValueRow("Total Stock",
  //                                         stock.totalStock.toString()),
  //                                     const DividerWidget(),
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ),
  //                         SizedBox(height: 8),
  //                         if (fuel.salesList != null &&
  //                             fuel.salesList!.isNotEmpty)
  //                           _buildSectionCard(
  //                             title: "${fuel.group} - Sales List",
  //                             content: Column(
  //                               children: fuel.salesList!.map((sale) {
  //                                 return Column(
  //                                   crossAxisAlignment:
  //                                       CrossAxisAlignment.start,
  //                                   children: [
  //                                     _buildKeyValueRow("Testing Quantity",
  //                                         sale.testingQuantity.toString()),
  //                                     const DividerWidget(),
  //                                     _buildKeyValueRow(
  //                                         "Sales", sale.todaysSales.toString()),
  //                                     const DividerWidget(),
  //                                     _buildKeyValueRow("Cumulative Sales",
  //                                         sale.cumulativeSales.toString()),
  //                                     const DividerWidget(),
  //                                   ],
  //                                 );
  //                               }).toList(),
  //                             ),
  //                           ),
  //                         SizedBox(height: 8),
  //                         if (fuel.meterList != null &&
  //                             fuel.meterList!.isNotEmpty)
  //                           ...fuel.meterList!.map((meter) {
  //                             return _buildSectionCard(
  //                               title:
  //                                   "${fuel.group} - Meter (${meter.dispensingUnitSNo})",
  //                               content: Column(
  //                                 children: meter.nozzles!.map((nozzle) {
  //                                   return Column(
  //                                     crossAxisAlignment:
  //                                         CrossAxisAlignment.start,
  //                                     children: [
  //                                       _buildKeyValueRow(
  //                                           "Nozzle No",
  //                                           nozzle.nozzle!.nozzleNumber
  //                                               .toString()),
  //                                       const DividerWidget(),
  //                                       _buildKeyValueRow("Opening Reading",
  //                                           nozzle.openingReading.toString()),
  //                                       const DividerWidget(),
  //                                       _buildKeyValueRow("Closing Reading",
  //                                           nozzle.closingReading.toString()),
  //                                       const DividerWidget(),
  //                                       _buildKeyValueRow("Sale Amount",
  //                                           nozzle.saleAmount.toString()),
  //                                       const DividerWidget(),
  //                                       _buildKeyValueRow("Sale Volume",
  //                                           nozzle.saleVolume.toString()),
  //                                       const DividerWidget(),
  //                                     ],
  //                                   );
  //                                 }).toList(),
  //                               ),
  //                             );
  //                           }),
  //                       ],
  //                     ),
  //                   );
  //                 }).toList(),
  //               ],
  //             );
  //           },
  //           loading: () => Center(child: ColorLoader3()),
  //           error: (err, _) => Center(child: Text("Error: $err")),
  //         ),
  //       ),
  //     ),
  //   );
  // }

//   Widget _buildTabButtons() {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           _buildTabButton('MS', 0),
//           SizedBox(width: Constant.SIZE_08),
//           _buildTabButton('XP 95', 1),
//           SizedBox(width: Constant.SIZE_08),
//           _buildTabButton('HSD', 2),
//           SizedBox(width: Constant.SIZE_08),
//           _buildTabButton('XG', 3),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabButton(String title, int index) {
//     bool isSelected = selectedTabIndex == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedTabIndex = index;
//         });
//       },
//       child: Container(
//         padding: EdgeInsets.symmetric(
//             horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
//         decoration: BoxDecoration(
//           color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
//           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//           border: Border.all(
//             color: const Color(0xFFC6C6C6),
//             width: 0.5,
//           ),
//         ),
//         child: Text(
//           title,
//           style: AppStyles.customTextStyle(
//               context,
//               isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionCard({required String title, required Widget content}) {
//     return Container(
//       decoration: AppStyles.listCardContainerDecoration(context),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
//             ),
//             const SizedBox(height: 12),
//             content,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLabelRow(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
//       child: Text(
//         label,
//         style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//             Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//       ),
//     );
//   }

//   Widget _buildKeyValueRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(
//         vertical: 4,
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(label,
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     FontWeight.w400,
//                     Constant.CONTAINER_SIZE_14)),
//           ),
//           Text(":"),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(value.toString(),
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
