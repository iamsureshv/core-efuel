import 'dart:convert';

import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/provider/provider.dart';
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
  int selectedTabIndex = 0;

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
        return parts[0]; // returns just the date part: '22-04-2025'
      }
      return dateTimeString;
    } catch (e) {
      return dateTimeString;
    }
  }

  // String formatDateOnly(String? dateStr) {
  //   if (dateStr == null || dateStr.isEmpty) return '';

  //   try {
  //     final parsedDate = DateTime.parse(dateStr);
  //     return '${parsedDate.day.toString().padLeft(2, '0')}-'
  //         '${parsedDate.month.toString().padLeft(2, '0')}-'
  //         '${parsedDate.year}';
  //   } catch (e) {
  //     return dateStr;
  //   }
  // }

  @override
  Widget build(
    BuildContext context,
  ) {
    var params = jsonEncode({
      "petrolPumpId": 2,
      "saleDate": _formatDate(widget.salesDate),
      "partUrl": NetworkUrl.viewDsrUrl
    });

    final nonFuelSaleDetailsAsync =
        ref.watch(viewDailyRegisterProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Daily Sales Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          IconButton(
            onPressed: () {
              nonFuelSaleDetailsAsync.whenOrNull(data: (data) {
                var report = data.first;

                NavUtil.navigateToPushScreen(context,
                    CreateDailySalesRegister(isEdit: true, report: report));
              });
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: nonFuelSaleDetailsAsync.when(
          data: (data) {
            final grouped = <String, List<Map<String, dynamic>>>{};

            for (var report in data) {
              for (var fuel in report.fuelTypes ?? []) {
                grouped.putIfAbsent(fuel.group, () => []).add({
                  "saleDate": report.saleDate,
                  "createdBy": report.createdBy,
                  ...fuel.toJson(),
                });
              }
            }

            final groupKeys = grouped.keys.toList();

            return Column(
              children: [
                Row(
                  children: grouped[groupKeys[selectedTabIndex]]!.map((item) {
                    return Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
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
                          // TextButton(
                          //   onPressed: () {
                          //     // Show image in dialog
                          //     showDialog(
                          //       context: context,
                          //       builder: (_) => AlertDialog(
                          //         content: Image.memory(base64Decode(
                          //           item["dailySalesReport"].split(',').last,
                          //         )),
                          //       ),
                          //     );
                          //   },
                          //   child: Text(
                          //     "View Photo",
                          //     style: AppStyles.customTextStyle(
                          //       context,
                          //       Constant.GREEN_PRIMARY,
                          //       Constant.FONT_WEIGHT_500,
                          //       Constant.CONTAINER_SIZE_14,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                // Horizontal Tab Bar
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: groupKeys.length,
                    itemBuilder: (context, index) {
                      final isSelected = selectedTabIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => selectedTabIndex = index),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_13,
                              vertical: Constant.SIZE_08),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Constant.BLACK_PRIMARY
                                : Constant.transparent,
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                            border: Border.all(
                              color: const Color(0xFFC6C6C6),
                              width: 0.5,
                            ),
                          ),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 6),
                          child: Center(
                            child: Text(
                              groupKeys[index],
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Tab Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: grouped[groupKeys[selectedTabIndex]]!.map((item) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item['dipLists'] != null)
                            Container(
                              width: double.infinity,
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              padding: EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Dip List",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  ...List.from(item['dipLists']).map((dip) =>
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: Text("Dip",
                                                      style: AppStyles.customTextStyle(
                                                          context,
                                                          Constant
                                                              .BLACK_SECONDARY,
                                                          FontWeight.w400,
                                                          Constant
                                                              .CONTAINER_SIZE_14))),
                                              Text(":"),
                                              Expanded(
                                                  child: Align(
                                                alignment: Alignment.topRight,
                                                child: Text(" ${dip['dip']}",
                                                    style: AppStyles
                                                        .customTextStyle(
                                                            context,
                                                            Constant
                                                                .BLACK_PRIMARY,
                                                            FontWeight.w500,
                                                            Constant
                                                                .CONTAINER_SIZE_16)),
                                              )),
                                            ],
                                          ),
                                          DividerWidget(),
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: Text("Water Dip",
                                                      style: AppStyles.customTextStyle(
                                                          context,
                                                          Constant
                                                              .BLACK_SECONDARY,
                                                          FontWeight.w400,
                                                          Constant
                                                              .CONTAINER_SIZE_14))),
                                              Text(":"),
                                              Expanded(
                                                  child: Align(
                                                alignment: Alignment.topRight,
                                                child: Text(
                                                    " ${dip['waterDip']}",
                                                    style: AppStyles
                                                        .customTextStyle(
                                                            context,
                                                            Constant
                                                                .BLACK_PRIMARY,
                                                            FontWeight.w500,
                                                            Constant
                                                                .CONTAINER_SIZE_16)),
                                              )),
                                            ],
                                          ),
                                          DividerWidget(),
                                        ],
                                      )),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          if (item['salesList'] != null)
                            Container(
                              width: double.infinity,
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              padding: EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Sales List",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20),
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  ...List.from(item['salesList']).map(
                                    (sale) => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text("Testing Quantity",
                                                    style: AppStyles.customTextStyle(
                                                        context,
                                                        Constant
                                                            .BLACK_SECONDARY,
                                                        FontWeight.w400,
                                                        Constant
                                                            .CONTAINER_SIZE_14))),
                                            Text(":"),
                                            Expanded(
                                                child: Align(
                                              alignment: Alignment.topRight,
                                              child: Text(
                                                  " ${sale['testingQuantity']}",
                                                  style: AppStyles.customTextStyle(
                                                      context,
                                                      Constant.BLACK_PRIMARY,
                                                      FontWeight.w500,
                                                      Constant
                                                          .CONTAINER_SIZE_16)),
                                            )),
                                          ],
                                        ),
                                        DividerWidget(),
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text("Sales",
                                                    style: AppStyles.customTextStyle(
                                                        context,
                                                        Constant
                                                            .BLACK_SECONDARY,
                                                        FontWeight.w400,
                                                        Constant
                                                            .CONTAINER_SIZE_14))),
                                            Text(":"),
                                            Expanded(
                                                child: Align(
                                              alignment: Alignment.topRight,
                                              child: Text(
                                                  " ${sale['todaysSales']}",
                                                  style: AppStyles.customTextStyle(
                                                      context,
                                                      Constant.BLACK_PRIMARY,
                                                      FontWeight.w500,
                                                      Constant
                                                          .CONTAINER_SIZE_16)),
                                            )),
                                          ],
                                        ),
                                        DividerWidget(),
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text("Cumulative Sales",
                                                    style: AppStyles.customTextStyle(
                                                        context,
                                                        Constant
                                                            .BLACK_SECONDARY,
                                                        FontWeight.w400,
                                                        Constant
                                                            .CONTAINER_SIZE_14))),
                                            Text(":"),
                                            Expanded(
                                              child: Align(
                                                alignment: Alignment.topRight,
                                                child: Text(
                                                    " ${sale['cumulativeSales']}",
                                                    style: AppStyles
                                                        .customTextStyle(
                                                            context,
                                                            Constant
                                                                .BLACK_PRIMARY,
                                                            FontWeight.w500,
                                                            Constant
                                                                .CONTAINER_SIZE_16)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          // if (item['stockList'] != null)
                          //   Container(
                          //     width: double.infinity,
                          //     decoration: AppStyles.listCardContainerDecoration(
                          //         context),
                          //     padding: EdgeInsets.all(8),
                          //     child: Column(
                          //       crossAxisAlignment: CrossAxisAlignment.start,
                          //       children: [
                          //         if (item['stockList'] != null)
                          //           Text(
                          //             "Stock Details",
                          //             style: AppStyles.customTextStyle(
                          //                 context,
                          //                 Constant.BLACK_PRIMARY,
                          //                 Constant.FONT_WEIGHT_600,
                          //                 Constant.CONTAINER_SIZE_20),
                          //           ),
                          //         ...List.from(item['stockList']).map(
                          //           (sale) => Column(
                          //             crossAxisAlignment:
                          //                 CrossAxisAlignment.start,
                          //             children: [
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text("Opening Stock",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                       child: Align(
                          //                     alignment: Alignment.topRight,
                          //                     child: Text(
                          //                         " ${sale['openingStock']}",
                          //                         style: AppStyles.customTextStyle(
                          //                             context,
                          //                             Constant.BLACK_PRIMARY,
                          //                             FontWeight.w500,
                          //                             Constant
                          //                                 .CONTAINER_SIZE_16)),
                          //                   )),
                          //                 ],
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text("Receipt",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                       child: Align(
                          //                     alignment: Alignment.topRight,
                          //                     child: Text(" ${sale['receipt']}",
                          //                         style: AppStyles.customTextStyle(
                          //                             context,
                          //                             Constant.BLACK_PRIMARY,
                          //                             FontWeight.w500,
                          //                             Constant
                          //                                 .CONTAINER_SIZE_16)),
                          //                   )),
                          //                 ],
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text("Total Stock",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                     child: Align(
                          //                       alignment: Alignment.topRight,
                          //                       child: Text(
                          //                           " ${sale['totalStock']}",
                          //                           style: AppStyles
                          //                               .customTextStyle(
                          //                                   context,
                          //                                   Constant
                          //                                       .BLACK_PRIMARY,
                          //                                   FontWeight.w500,
                          //                                   Constant
                          //                                       .CONTAINER_SIZE_16)),
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ],
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // const SizedBox(height: 8),
                          // if (item['meterList'] != null)
                          //   Container(
                          //     width: double.infinity,
                          //     decoration: AppStyles.listCardContainerDecoration(
                          //         context),
                          //     padding: EdgeInsets.all(8),
                          //     child: Column(
                          //       crossAxisAlignment: CrossAxisAlignment.start,
                          //       children: [
                          //         if (item['meterList'] != null)
                          //           Text(
                          //             "Meter Reading ",
                          //             style: AppStyles.customTextStyle(
                          //                 context,
                          //                 Constant.BLACK_PRIMARY,
                          //                 Constant.FONT_WEIGHT_600,
                          //                 Constant.CONTAINER_SIZE_20),
                          //           ),
                          //         ...List.from(item['meterReading']).map(
                          //           (sale) => Column(
                          //             crossAxisAlignment:
                          //                 CrossAxisAlignment.start,
                          //             children: [
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text(
                          //                           "Dispensing Unit SNo",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                       child: Align(
                          //                     alignment: Alignment.topRight,
                          //                     child: Text(
                          //                         " ${sale['openingStock']}",
                          //                         style: AppStyles.customTextStyle(
                          //                             context,
                          //                             Constant.BLACK_PRIMARY,
                          //                             FontWeight.w500,
                          //                             Constant
                          //                                 .CONTAINER_SIZE_16)),
                          //                   )),
                          //                 ],
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text("Receipt",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                       child: Align(
                          //                     alignment: Alignment.topRight,
                          //                     child: Text(" ${sale['receipt']}",
                          //                         style: AppStyles.customTextStyle(
                          //                             context,
                          //                             Constant.BLACK_PRIMARY,
                          //                             FontWeight.w500,
                          //                             Constant
                          //                                 .CONTAINER_SIZE_16)),
                          //                   )),
                          //                 ],
                          //               ),
                          //               Row(
                          //                 children: [
                          //                   Expanded(
                          //                       child: Text("Total Stock",
                          //                           style: AppStyles.customTextStyle(
                          //                               context,
                          //                               Constant
                          //                                   .BLACK_SECONDARY,
                          //                               FontWeight.w400,
                          //                               Constant
                          //                                   .CONTAINER_SIZE_14))),
                          //                   Text(":"),
                          //                   Expanded(
                          //                     child: Align(
                          //                       alignment: Alignment.topRight,
                          //                       child: Text(
                          //                           " ${sale['totalStock']}",
                          //                           style: AppStyles
                          //                               .customTextStyle(
                          //                                   context,
                          //                                   Constant
                          //                                       .BLACK_PRIMARY,
                          //                                   FontWeight.w500,
                          //                                   Constant
                          //                                       .CONTAINER_SIZE_16)),
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ],
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }
}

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
