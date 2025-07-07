import 'dart:convert';

import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class NonFuelPurchasePreviewScreen extends ConsumerWidget {
  const NonFuelPurchasePreviewScreen({super.key, required this.purchaseId});

  final int purchaseId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var params = jsonEncode({
      "purchaseId": purchaseId,
      "requestedType": "Non-fuel",
    });
    final fuelDataAsync = ref.watch(getNonFuelPurchaseListProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Center(
          child: Text(
            "Purchase Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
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
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              fuelDataAsync.when(
                data: (fuelList) {
                  final fuelData = fuelList.first;
                  return NavUtil.navigateToPushScreen(
                    context,
                    PurchaseTabScreen(
                        nonFuelData: fuelData,
                        isEdit: true,
                        isSelected: PurchaseStockTab.nonFuel),
                  );
                },
                loading: () => Container(),
                error: (err, stack) => Text(
                  "0.0",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: fuelDataAsync.when(
          data: (fuelList) {
            if (fuelList.isEmpty) {
              return const Center(child: Text("No data available."));
            }

            final fuelData = fuelList.first;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSectionCard(
                    context: context,
                    title: 'Invoice PDF',
                    child: Row(
                      children: [
                        const Icon(Icons.insert_drive_file, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            (fuelData.invoicePdfFileName ?? 'N/A')
                                .split("\\")
                                .last,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildSectionCard(
                    context: context,
                    title: 'Invoice Details',
                    child: Column(
                      children: [
                        _buildKeyValueRow(context, 'Vendor',
                            fuelData.nonFuelData?.vendorName ?? 'N/A'),
                        DividerWidget(),
                        _buildKeyValueRow(context, 'Invoice Date',
                            fuelData.nonFuelData?.invoiceDate ?? 'N/A'),
                        DividerWidget(),
                        _buildKeyValueRow(context, 'Invoice Number',
                            fuelData.nonFuelData?.invoiceNo ?? 'N/A'),
                        DividerWidget(),
                        _buildKeyValueRow(context, 'Delivery Date',
                            fuelData.nonFuelData?.deliveryDate ?? 'N/A'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Round Off',
                            fuelData.nonFuelData?.roundOff
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Gross Amount',
                            fuelData.nonFuelData?.grossAmount
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Schema Discount',
                            fuelData.nonFuelData?.schemaDiscount
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Taxable Amount',
                            fuelData.nonFuelData?.taxableAmount
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'CGST',
                            fuelData.nonFuelData?.cgst?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'SGST',
                            fuelData.nonFuelData?.sgst?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Net Total',
                            fuelData.nonFuelData?.netTotal
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                        DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Invoice Amount',
                            fuelData.nonFuelData?.invoiceAmount
                                    ?.toStringAsFixed(2) ??
                                '0.00'),
                      ],
                    ),
                  ),
                  _buildSectionCard(
                    context: context,
                    title: 'Product Details',
                    child: Column(
                      children: (fuelData.productDetails ?? [])
                          .map<Widget>((product) {
                        return Column(
                          children: [
                            _buildKeyValueRow(context, 'Category',
                                product.productCategory ?? 'N/A'),
                            _buildKeyValueRow(
                                context, 'Type', product.productType ?? 'N/A'),
                            _buildKeyValueRow(
                                context, 'Name', product.productName ?? 'N/A'),
                            _buildKeyValueRow(context, 'Quantity',
                                product.uomQuantity?.toString() ?? '0'),
                            _buildKeyValueRow(context, 'Price',
                                product.price?.toStringAsFixed(2) ?? '0.00'),
                            const Divider(),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              Center(child: Text('Error: ${error.toString()}')),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title,
      required Widget child,
      required BuildContext context}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.listCardContainerDecoration(context),
      // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // elevation: 0,
      // color: const Color(0xFFF7F7F7),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  // Widget _buildKeyValueRow(String key, String value) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 4.0),
  //     child: Row(
  //       children: [
  //         Expanded(
  //             child: Text('$key :',
  //                 style: const TextStyle(fontWeight: FontWeight.w500))),
  //         const SizedBox(width: 8),
  //         Expanded(
  //           child: Text(
  //             value,
  //             textAlign: TextAlign.right,
  //             style: const TextStyle(fontWeight: FontWeight.w600),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildKeyValueRow(BuildContext context, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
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
