import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class FuelStockSection extends ConsumerStatefulWidget {
  final int petrolPumpId;
  final bool addButton;

  const FuelStockSection({
    super.key,
    required this.petrolPumpId,
    this.addButton = false,
  });

  @override
  ConsumerState<FuelStockSection> createState() => _FuelStockSectionState();
}

class _FuelStockSectionState extends ConsumerState<FuelStockSection> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final fontSizeHeader = screenWidth * 0.06;
    final fontSizeViewAll = screenWidth * 0.035;
    final params = jsonEncode({
      'petrolPumpId': widget.petrolPumpId,
      'partUrl': NetworkUrl.allFuelStockUrl,
    });

    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          context,
          "Fuel Stock",
          () {
            NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
          },
          fontSizeHeader,
          fontSizeViewAll,
        ),
        fuelStockLevel.when(
          data: (stockList) {
            final fuelList = stockList.fuelStockList;
            if (fuelList == null || fuelList.isEmpty) {
              return _noDataMessage(
                  context, "No fuel stock data available", screenHeight);
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.01,
                // horizontal: screenWidth * 0.01,
              ),
              child: Row(
                children: [
                  ...fuelList.map((item) => _buildStockCard(
                      context, item, screenWidth, screenHeight)),
                  if (widget.addButton)
                    _buildAddButton(context, screenWidth, screenHeight),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => _errorWidget(context, err, screenHeight),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, String title, VoidCallback onTap,
      double fontSizeTitle, double fontSizeViewAll) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
      child: Row(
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
      ),
    );
  }

  Widget _buildStockCard(BuildContext context, dynamic item, double screenWidth,
      double screenHeight) {
    return Container(
      width: screenWidth * 0.4,
      margin: EdgeInsets.only(right: screenWidth * 0.025),
      padding: EdgeInsets.all(screenWidth * 0.035),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "${item.fuelType ?? 'N/A'} ",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  screenWidth * 0.045,
                ),
              ),
              Text(
                "/ Tank ${item.tank ?? 'N/A'}",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  screenWidth * 0.03,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.008),
          Text(
            "${item.tankCapacity ?? 0} ${item.uom ?? ''}",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              screenWidth * 0.055,
            ),
          ),
        ],
      ),
    );
  }

  Widget _noDataMessage(
          BuildContext context, String message, double screenHeight) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
        child: Center(
          child: Text(
            message,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500,
              screenHeight * 0.025,
            ),
          ),
        ),
      );

  Widget _errorWidget(BuildContext context, Object err, double screenHeight) =>
      Center(
        child: Padding(
          padding: EdgeInsets.all(screenHeight * 0.02),
          child: Text(
            "$err",
            style: AppStyles.customTextStyle(
              context,
              Constant.RED_PRIMARY,
              Constant.FONT_WEIGHT_500,
              screenHeight * 0.02,
            ),
          ),
        ),
      );

  Widget _buildAddButton(
          BuildContext context, double screenWidth, double screenHeight) =>
      Container(
        width: screenWidth * 0.4,
        margin: EdgeInsets.only(right: screenWidth * 0.025),
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: AppStyles.cardContainerDecoration(context),
        child: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
      );
}


// import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// class FuelStockSection extends ConsumerStatefulWidget {
//   final int petrolPumpId;
//   final bool addButton;

//   const FuelStockSection({
//     super.key,
//     required this.petrolPumpId,
//     this.addButton = false,
//   });

//   @override
//   ConsumerState<FuelStockSection> createState() => _FuelStockSectionState();
// }

// class _FuelStockSectionState extends ConsumerState<FuelStockSection> {
//   @override
//   Widget build(BuildContext context) {
//     final params = jsonEncode({
//       'petrolPumpId': widget.petrolPumpId,
//       'partUrl': NetworkUrl.allFuelStockUrl,
//     });

//     final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildHeader(context, "Fuel Stock", () {
//           NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
//         }),
//         fuelStockLevel.when(
//           data: (stockList) {
//             final fuelList = stockList.fuelStockList;
//             if (fuelList == null || fuelList.isEmpty) {
//               return _noDataMessage(context, "No fuel stock data available");
//             }

//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.symmetric(
//                 vertical: Constant.SIZE_08,
//                 horizontal: Constant.SIZE_02,
//               ),
//               child: Row(
//                 children: [
//                   ...fuelList.map((item) => _buildStockCard(context, item)),
//                   if (widget.addButton) _buildAddButton(context),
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
//         Text(
//           title,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             Constant.FONT_WEIGHT_600,
//             Constant.CONTAINER_SIZE_24,
//           ),
//         ),
//         GestureDetector(
//           onTap: onTap,
//           child: Text(
//             StringsUtil.VIEW_ALL,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.GREEN_PRIMARY,
//               Constant.FONT_WEIGHT_400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStockCard(BuildContext context, dynamic item) {
//     return Container(
//       width: Constant.CONTAINER_SIZE_150,
//       margin: EdgeInsets.only(right: Constant.SIZE_08),
//       padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Text(
//                 "${item.fuelType ?? 'N/A'} ",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//               Text(
//                 "/ Tank ${item.tank ?? 'N/A'}",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_12,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: Constant.SIZE_06),
//           Text(
//             "${item.tankCapacity ?? 0} ${item.uom ?? ''}",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _noDataMessage(BuildContext context, String message) => Padding(
//         padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
//         child: Center(
//           child: Text(
//             message,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_SECONDARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//         ),
//       );

//   Widget _errorWidget(BuildContext context, Object err) => Center(
//         child: Padding(
//           padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//           child: Text(
//             "$err",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.RED_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ),
//       );

//   Widget _buildAddButton(context) => Container(
//         width: Constant.CONTAINER_SIZE_150,
//         margin: EdgeInsets.only(right: Constant.CONTAINER_SIZE_12),
//         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//         decoration: AppStyles.cardContainerDecoration(context),
//         child: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
//       );
// }
