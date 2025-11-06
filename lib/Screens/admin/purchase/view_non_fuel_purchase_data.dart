import 'package:efuelsoft/common/app_imports.dart';

class NonFuelPurchasePreviewScreen extends ConsumerWidget {
  const NonFuelPurchasePreviewScreen({super.key, required this.purchaseId});

  final int purchaseId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var params = jsonEncode({
      "purchaseId": purchaseId,
      "requestedType": "Non-fuel",
      "partUrl": NetworkUrl.viewPurchaseUrl
    });
    final fuelDataAsync = ref.watch(viewNonFuelPurchaseProvider(params));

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
              return Center(
                  child: Text(
                "No data available.",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ));
            }

            final fuelData = fuelList.first;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSectionCard(
                    context: context,
                    title: 'Invoice PDF',
                    child: GestureDetector(
                      onTap: () {
                        NavUtil.navigateToPushScreen(
                            context,
                            ImagePreviewPage(
                                imageUrls: [fuelData.invoicePdfFileName]));
                      },
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            ImageAndSvgUtils.FILE_PLASEHOLDER_SVG,
                            color: Constant.BLACK_SECONDARY,
                          ),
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
                  ),

                  if (fuelData.nonFuelData != null)
                    _buildSectionCard(
                      context: context,
                      title: 'Invoice Details',
                      child: Column(
                        children: [
                          _buildKeyValueRow(context, 'Vendor',
                              fuelData.nonFuelData?.vendorName ?? 'N/A'),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Invoice Date',
                              Utils.toSlashDateFormat(
                                  fuelData.nonFuelData?.invoiceDate ?? '')),
                          const DividerWidget(),
                          _buildKeyValueRow(context, 'Invoice Number',
                              fuelData.nonFuelData?.invoiceNo ?? 'N/A'),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Delivery Date',
                              Utils.toSlashDateFormat(
                                  fuelData.nonFuelData?.deliveryDate ?? '')),
                          // fuelData.nonFuelData?.deliveryDate ?? 'N/A'),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Round Off',
                              fuelData.nonFuelData?.roundOff
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Gross Amount',
                              fuelData.nonFuelData?.grossAmount
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Scheme Discount',
                              fuelData.nonFuelData?.schemaDiscount
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Taxable Amount',
                              fuelData.nonFuelData?.taxableAmount
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'CGST',
                              fuelData.nonFuelData?.cgst?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'SGST',
                              fuelData.nonFuelData?.sgst?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Net Total',
                              fuelData.nonFuelData?.netTotal
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                          const DividerWidget(),
                          _buildKeyValueRow(
                              context,
                              'Invoice Amount',
                              fuelData.nonFuelData?.invoiceAmount
                                      ?.toStringAsFixed(2) ??
                                  '0.00',
                              isIcon: true),
                        ],
                      ),
                    ),

                  // ✅ Product Details
                  _buildSectionCard(
                    context: context,
                    title: 'Product Details',
                    child: (fuelData.productDetails == null ||
                            fuelData.productDetails!.isEmpty)
                        ? Center(
                            child: Text(
                            "No product found",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ))
                        : Column(
                            children: fuelData.productDetails!
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final product = entry.value;

                              return Column(
                                children: [
                                  _buildKeyValueRow(context, 'Product Category',
                                      product.productCategory ?? 'N/A'),
                                  const DividerWidget(),
                                  _buildKeyValueRow(context, 'Product Type',
                                      product.productType ?? 'N/A'),
                                  const DividerWidget(),
                                  _buildKeyValueRow(context, 'Product Name',
                                      product.productName ?? 'N/A'),
                                  const DividerWidget(),
                                  _buildKeyValueRow(context, 'UOM/Quantity',
                                      product.uomQuantity?.toString() ?? '0'),
                                  const DividerWidget(),
                                  _buildKeyValueRow(
                                    context,
                                    'Price',
                                    product.price?.toStringAsFixed(2) ?? '0.00',
                                    isIcon: true,
                                  ),
                                  // ✅ Only add divider between items, not after the last one
                                  if (index <
                                      fuelData.productDetails!.length - 1)
                                    const Divider(),
                                ],
                              );
                            }).toList(),
                          ),
                    // : Column(
                    //     children:
                    //         fuelData.productDetails!.map<Widget>((product) {
                    //       return Column(
                    //         children: [
                    //           _buildKeyValueRow(context, 'Category',
                    //               product.productCategory ?? 'N/A'),
                    //           _buildKeyValueRow(context, 'Type',
                    //               product.productType ?? 'N/A'),
                    //           _buildKeyValueRow(context, 'Name',
                    //               product.productName ?? 'N/A'),
                    //           _buildKeyValueRow(context, 'Quantity',
                    //               product.uomQuantity?.toString() ?? '0'),
                    //           _buildKeyValueRow(
                    //               context,
                    //               'Price',
                    //               product.price?.toStringAsFixed(2) ??
                    //                   '0.00',
                    //               isIcon: true),
                    //           const Divider(),
                    //         ],
                    //       );
                    //     }).toList(),
                    // ),
                  ),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (error, stack) => Center(
              child: Text(
            error.toString(),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          )),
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

  Widget _buildKeyValueRow(BuildContext context, String label, dynamic value,
      {bool isIcon = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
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
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: RichText(
                textAlign: TextAlign.right,
                text: TextSpan(
                  children: [
                    if (isIcon)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        ),
                      ),
                    if (isIcon) const WidgetSpan(child: SizedBox(width: 4)),
                    TextSpan(
                      text: value.toString(),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Expanded(
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.end,
          //     children: [
          //       Flexible(
          //         child: Row(
          //           mainAxisAlignment: MainAxisAlignment.end,
          //           children: [
          //             (isIcon)
          //                 ? Align(
          //                     alignment: Alignment.centerRight,
          //                     child: SvgPicture.asset(
          //                       ImageAndSvgUtils.RUPEE_SVG,
          //                       width: Constant.CONTAINER_SIZE_12,
          //                       height: Constant.CONTAINER_SIZE_12,
          //                     ),
          //                   )
          //                 : const SizedBox.shrink(),
          //             SizedBox(width: Constant.SIZE_04),
          //             Expanded(
          //               child: Align(
          //                 alignment: Alignment.centerRight,
          //                 child: Text(
          //                   value.toString(),
          //                   textAlign: TextAlign.right,
          //                   style: AppStyles.customTextStyle(
          //                     context,
          //                     Constant.BLACK_PRIMARY,
          //                     FontWeight.w500,
          //                     Constant.CONTAINER_SIZE_16,
          //                   ),
          //                 ),
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
