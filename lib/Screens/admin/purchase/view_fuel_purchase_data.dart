import 'package:efuelsoft/common/app_imports.dart';

class FuelPurchasePreviewScreen extends ConsumerWidget {
  const FuelPurchasePreviewScreen({super.key, required this.purchaseId});

  final int purchaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var params = jsonEncode({
      "purchaseId": purchaseId,
      "requestedType": "Fuel",
    });
    final fuelDataAsync = ref.watch(getFuelPurchaseListProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Purchase Details",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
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
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              fuelDataAsync.when(
                data: (fuelList) {
                  final fuelData = fuelList.first;
                  return NavUtil.navigateToPushScreen(
                    context,
                    PurchaseTabScreen(
                        fuelData: fuelData,
                        isEdit: true,
                        isSelected: PurchaseStockTab.fuel),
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
              return Utils.buildErrorMessage(
                  context, StringsUtil.NO_DATA_AVAILABLE);
            }

            final fuelData = fuelList.first;

            return SingleChildScrollView(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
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
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: Constant.CONTAINER_SIZE_12,
                            vertical: Constant.CONTAINER_SIZE_12),
                        decoration: BoxDecoration(
                          color: Constant.WHITE_SECONDARY,
                          borderRadius: BorderRadius.circular(Constant.SIZE_10),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              ImageAndSvgUtils.FILE_PLASEHOLDER_SVG,
                              color: Constant.BLACK_SECONDARY,
                            ),
                            SizedBox(width: Constant.SIZE_08),
                            Expanded(
                              child: Text(
                                (fuelData.invoicePdfFileName ?? 'N/A')
                                    .split("\\")
                                    .last,
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildSectionCard(
                    context: context,
                    title: 'Invoice Details',
                    child: Column(
                      children: [
                        _buildKeyValueRow(context, 'Vendor',
                            fuelData.fuelData?.vendorName ?? '-'),
                        const DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Invoice Date',
                            Utils.toSlashDateFormat(
                                fuelData.fuelData?.invoiceDate ?? "")),
                        const DividerWidget(),
                        _buildKeyValueRow(context, 'Invoice Number',
                            fuelData.fuelData?.invoiceNo ?? '-'),
                        const DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Delivery Date',
                            Utils.toSlashDateFormat(
                                fuelData.fuelData?.deliveryDate ?? "")),
                        const DividerWidget(),
                        _buildKeyValueRow(
                            context,
                            'Round Off',
                            fuelData.fuelData?.roundOff?.toStringAsFixed(2) ??
                                '0.00',
                            isIcon: true),
                        const DividerWidget(),
                        _buildKeyValueRow(
                          context,
                          'Invoice Amount',
                          fuelData.fuelData?.invoiceAmount
                                  ?.toStringAsFixed(2) ??
                              '0.00',
                          isIcon: true,
                        ),
                      ],
                    ),
                  ),
                  ...(fuelData.fuelTypes ?? []).map((fuel) => _buildSectionCard(
                        context: context,
                        title: fuel.fuelType ?? '-',
                        child: Column(
                          children: [
                            _buildKeyValueRow(
                                context,
                                '${fuel.fuelType ?? "Fuel"} (In Liter)',
                                fuel.litres?.toString() ?? '0'),
                            const DividerWidget(),
                            _buildKeyValueRow(context, 'Base Value',
                                fuel.baseValue?.toStringAsFixed(2) ?? '0.00',
                                isIcon: true),
                            const DividerWidget(),
                            _buildKeyValueRow(context, 'VAT',
                                fuel.vat?.toStringAsFixed(2) ?? '0.00',
                                isIcon: true),
                            const DividerWidget(),
                            _buildKeyValueRow(context, 'TCS',
                                fuel.tcs?.toStringAsFixed(2) ?? '0.00',
                                isIcon: true),
                            const DividerWidget(),
                            _buildKeyValueRow(
                              context,
                              '${fuel.fuelType ?? "Fuel"} Amount',
                              fuel.amount?.toStringAsFixed(2) ?? '0.00',
                              isIcon: true,
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            );
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (error, stack) => Center(child: Text(error.toString())),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title,
      required Widget child,
      required BuildContext context}) {
    return Container(
      margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_16,
            vertical: Constant.CONTAINER_SIZE_12),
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
            SizedBox(height: Constant.CONTAINER_SIZE_12),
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
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14)),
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
                        child: SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                            width: Constant.CONTAINER_SIZE_12,
                            height: Constant.CONTAINER_SIZE_12),
                      ),
                    if (isIcon)
                      WidgetSpan(child: SizedBox(width: Constant.SIZE_04)),
                    TextSpan(
                        text: value.toString(),
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
