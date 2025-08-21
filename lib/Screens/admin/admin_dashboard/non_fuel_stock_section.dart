import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class NonFuelStockSection extends ConsumerWidget {
  final int petrolPumpId;
  final bool addButton;

  const NonFuelStockSection({
    super.key,
    required this.petrolPumpId,
    this.addButton = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allNonFuelStockUrl,
    });

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive measurements
    final horizontalPadding = screenWidth * 0.04;
    final verticalPadding = screenHeight * 0.02;
    final cardWidth = screenWidth * 0.38;
    final cardPadding = screenWidth * 0.03;
    final cardSpacing = screenWidth * 0.02;
    final smallSpacing = screenHeight * 0.007;

    // Responsive fonts
    final fontSizeTitle = screenWidth * 0.045;
    final fontSizeSubtitle = screenWidth * 0.035;
    final fontSizeQuantity = screenWidth * 0.05;
    final fontSizeHeader = screenWidth * 0.06;
    final fontSizeViewAll = screenWidth * 0.035;

    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(params));

    return Padding(
      padding: EdgeInsets.symmetric(
        // horizontal: horizontalPadding,
        vertical: verticalPadding * 0.5, // header spacing
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            context,
            "Non-Fuel Stock",
            () {
              NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
            },
            fontSizeHeader,
            fontSizeViewAll,
          ),

          nonFuelStocksAsync.when(
            data: (stockList) {
              final fuelList = stockList.nonFuelStockList;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (fuelList != null && fuelList.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(vertical: verticalPadding),
                      child: Row(
                        children: [
                          ...fuelList.expand<Widget>((item) =>
                              item.productType?.map((ptype) {
                                final name = ptype.productType ?? '';
                                final qty =
                                    ptype.product?.first.quantity?.toInt() ?? 0;
                                return _buildStockCard(
                                  context,
                                  item.category ?? '',
                                  name,
                                  qty,
                                  cardWidth,
                                  cardPadding,
                                  smallSpacing,
                                  fontSizeTitle,
                                  fontSizeSubtitle,
                                  fontSizeQuantity,
                                  cardSpacing,
                                );
                              }) ??
                              []),
                          if (addButton)
                            _buildAddButton(
                              context,
                              cardWidth,
                              cardPadding,
                              cardSpacing,
                            ),
                        ],
                      ),
                    ),
                  if (fuelList == null || fuelList.isEmpty)
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: verticalPadding * 2.0),
                      child: Center(
                          child: _noDataMessage(
                              context, fontSizeQuantity, verticalPadding)),
                    ),
                ],
              );
            },
            loading: () => Padding(
              padding: EdgeInsets.symmetric(vertical: verticalPadding * 2.0),
              child: Center(child: ColorLoader3()),
            ),
            error: (err, stack) => Padding(
              padding: EdgeInsets.symmetric(vertical: verticalPadding * 2.0),
              child:
                  _errorWidget(context, err, fontSizeSubtitle, verticalPadding),
            ),
          ),

          // nonFuelStocksAsync.when(
          //   data: (stockList) {
          //     final fuelList = stockList.nonFuelStockList;
          //     if (fuelList == null || fuelList.isEmpty) {
          //       return Center(
          //         child: _noDataMessage(
          //             context, fontSizeQuantity, verticalPadding),
          //       );
          //     }

          //     return SingleChildScrollView(
          //       scrollDirection: Axis.horizontal,
          //       padding: EdgeInsets.symmetric(vertical: verticalPadding),
          //       child: Row(
          //         children: [
          //           ...fuelList.expand<Widget>((item) =>
          //               item.productType?.map((ptype) {
          //                 final name = ptype.productType ?? '';
          //                 final qty =
          //                     ptype.product?.first.quantity?.toInt() ?? 0;
          //                 return _buildStockCard(
          //                   context,
          //                   item.category ?? '',
          //                   name,
          //                   qty,
          //                   cardWidth,
          //                   cardPadding,
          //                   smallSpacing,
          //                   fontSizeTitle,
          //                   fontSizeSubtitle,
          //                   fontSizeQuantity,
          //                   cardSpacing,
          //                 );
          //               }) ??
          //               []),
          //           if (addButton)
          //             _buildAddButton(
          //               context,
          //               cardWidth,
          //               cardPadding,
          //               cardSpacing,
          //             ),
          //         ],
          //       ),
          //     );
          //   },
          //   loading: () => Center(child: ColorLoader3()),
          //   error: (err, stack) =>
          //       _errorWidget(context, err, fontSizeSubtitle, verticalPadding),
          // ),
        ],
      ),
    );
  }

  Widget _noDataMessage(
          BuildContext context, double fontSize, double verticalPadding) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        child: Center(
          child: Text(
            "No non-fuel stock data available",
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_SECONDARY, FontWeight.w500, fontSize),
          ),
        ),
      );

  Widget _errorWidget(BuildContext context, Object err, double fontSize,
          double verticalPadding) =>
      Center(
        child: Padding(
          padding: EdgeInsets.all(verticalPadding),
          child: Text(
            "$err",
            style: AppStyles.customTextStyle(
                context, Constant.RED_PRIMARY, FontWeight.w500, fontSize),
          ),
        ),
      );

  Widget _buildHeader(BuildContext context, String title, VoidCallback onTap,
      double fontSizeTitle, double fontSizeViewAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600, fontSizeTitle),
        ),
        GestureDetector(
          onTap: onTap,
          child: Text(
            StringsUtil.VIEW_ALL,
            style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_400, fontSizeViewAll),
          ),
        ),
      ],
    );
  }

  Widget _buildStockCard(
    BuildContext context,
    String category,
    String productType,
    int quantity,
    double width,
    double padding,
    double spacing,
    double fontTitle,
    double fontSubtitle,
    double fontQuantity,
    double rightMargin,
  ) {
    return Container(
      width: width,
      margin: EdgeInsets.only(right: rightMargin),
      padding: EdgeInsets.all(padding),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, fontTitle),
          ),
          SizedBox(height: spacing),
          Text(
            productType,
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400, fontSubtitle),
          ),
          SizedBox(height: spacing),
          Text(
            quantity.toString(),
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, fontQuantity),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(
    BuildContext context,
    double width,
    double padding,
    double rightMargin,
  ) =>
      Container(
        width: width,
        margin: EdgeInsets.only(right: rightMargin),
        padding: EdgeInsets.all(padding),
        decoration: AppStyles.cardContainerDecoration(context),
        child: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
      );
}
