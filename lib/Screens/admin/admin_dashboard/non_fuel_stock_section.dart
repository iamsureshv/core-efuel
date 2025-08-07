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
    final cardWidth = screenWidth * 0.38; // Around 150 at 390px width
    final cardPadding = screenWidth * 0.03;
    final cardSpacing = screenWidth * 0.02;
    final smallSpacing = screenHeight * 0.007;
    final fontSizeTitle = screenWidth * 0.045;
    final fontSizeSubtitle = screenWidth * 0.035;
    final fontSizeQuantity = screenWidth * 0.05;
    final fontSizeHeader = screenWidth * 0.06;
    final fontSizeViewAll = screenWidth * 0.035;

    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(params));

    return Column(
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
            if (fuelList == null || fuelList.isEmpty) {
              return _noDataMessage(context, fontSizeQuantity);
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                  vertical: verticalPadding, ),
              child: Row(
                children: [
                  ...fuelList.expand<Widget>((item) =>
                      item.productType?.map((ptype) {
                        final name = ptype.productType ?? '';
                        final qty = ptype.product?.first.quantity?.toInt() ?? 0;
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
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => _errorWidget(context, err, fontSizeSubtitle),
        ),
      ],
    );
  }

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

  Widget _noDataMessage(BuildContext context, double fontSize) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            "No non-fuel stock data available",
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_SECONDARY, FontWeight.w500, fontSize),
          ),
        ),
      );

  Widget _errorWidget(BuildContext context, Object err, double fontSize) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            "$err",
            style: AppStyles.customTextStyle(
                context, Constant.RED_PRIMARY, FontWeight.w500, fontSize),
          ),
        ),
      );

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


// class NonFuelStockSection extends ConsumerWidget {
//   final int petrolPumpId;
//   final bool addButton;
//   // final double screenHeight;

//   const NonFuelStockSection({
//     super.key,
//     required this.petrolPumpId,
//     this.addButton = false,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.allNonFuelStockUrl,
//     });

//     final screenHeight = MediaQuery.of(context).size.height;
//     final screenWidth = MediaQuery.of(context).size.width;

//     final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(params));

//     final horizontalPadding = screenWidth * 0.04; // ~16 on 400px width
//     final verticalPadding = screenHeight * 0.02; // ~16 on 800px height
//     final sectionSpacing = screenHeight * 0.02; // ~16 spacing between sections
//     final smallSpacing = screenHeight * 0.0125; // ~10
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildHeader(context, "Non-Fuel Stock", () {
//           NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
//         }),
//         nonFuelStocksAsync.when(
//           data: (stockList) {
//             final fuelList = stockList.nonFuelStockList;
//             if (fuelList == null || fuelList.isEmpty) {
//               return _noDataMessage(context);
//             }

//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
//               child: Row(
//                 children: [
//                   ...fuelList.expand<Widget>((item) =>
//                       item.productType?.map((ptype) {
//                         final name = ptype.productType ?? '';
//                         final qty = ptype.product?.first.quantity?.toInt() ?? 0;
//                         return _buildStockCard(
//                             context, item.category ?? '', name, qty);
//                       }) ??
//                       []),
//                   if (addButton) _buildAddButton(context),
//                 ],
//               ),
//             );
//           },
//           loading: () => Center(child: ColorLoader3()),
//           error: (err, stack) => _errorWidget(context, err),
//         ),
//       ],
//     );
//   }

//   Widget _buildHeader(BuildContext context, String title, VoidCallback onTap) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(title,
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24)),
//         GestureDetector(
//           onTap: onTap,
//           child: Text(StringsUtil.VIEW_ALL,
//               style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
//                   Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
//         ),
//       ],
//     );
//   }

//   Widget _buildStockCard(
//       BuildContext context, String category, String productType, int quantity) {
//     return Container(
//       width: Constant.CONTAINER_SIZE_150,
//       margin: const EdgeInsets.only(right: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(category,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500, 16)),
//           const SizedBox(height: 2),
//           Text(productType,
//               style: AppStyles.customTextStyle(context,
//                   Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, 14)),
//           const SizedBox(height: 2),
//           Text(quantity.toString(),
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_600, 20)),
//         ],
//       ),
//     );
//   }

//   Widget _noDataMessage(BuildContext context) => Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         child: Center(
//           child: Text("No non-fuel stock data available",
//               style: AppStyles.customTextStyle(
//                   context, Constant.BLACK_SECONDARY, FontWeight.w500, 20)),
//         ),
//       );

//   Widget _errorWidget(BuildContext context, Object err) => Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Text("$err",
//               style: AppStyles.customTextStyle(
//                   context, Constant.RED_PRIMARY, FontWeight.w500, 16)),
//         ),
//       );

//   Widget _buildAddButton(context) => Container(
//         width: Constant.CONTAINER_SIZE_150,
//         margin: const EdgeInsets.only(right: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: AppStyles.cardContainerDecoration(context),
//         child: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
//       );
// }
