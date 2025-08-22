import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class FuelStockSection extends ConsumerStatefulWidget {
  final int petrolPumpId;
  final bool addButton;
  final BoxConstraints constraints;

  const FuelStockSection({
    super.key,
    required this.petrolPumpId,
    this.addButton = false,
    required this.constraints,
  });

  @override
  ConsumerState<FuelStockSection> createState() => _FuelStockSectionState();
}

class _FuelStockSectionState extends ConsumerState<FuelStockSection> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = widget.constraints.maxHeight; // 👈 use constraints
    final screenWidth = widget.constraints.maxWidth; // 👈 use constraints

    final fontSizeHeader = screenWidth * 0.06;
    final fontSizeViewAll = screenWidth * 0.035;
    final verticalPadding = screenHeight * 0.02;

    final params = jsonEncode({
      'petrolPumpId': widget.petrolPumpId,
      'partUrl': NetworkUrl.allFuelStockUrl,
    });

    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

    return Container(
      // color: Constant.GREEN_PRIMARY,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildHeader(
              context,
              "Fuel Stock",
              () {
                NavUtil.navigateToPushScreen(
                    context, const StockLevelsScreen());
              },
              fontSizeHeader,
              fontSizeViewAll,
            ),
            fuelStockLevel.when(
                data: (stockList) {
                  final fuelList = stockList.fuelStockList;
                  if (fuelList == null || fuelList.isEmpty) {
                    return SizedBox(
                      height: screenHeight *
                          0.3, // or use Expanded if inside Column
                      child: Center(
                        child: _noDataMessage(
                          context,
                          "No fuel stock data available",
                          screenHeight,
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.01,
                    ),
                    child: Row(
                      children: [
                        ...fuelList.map((item) => _buildStockCard(
                              context,
                              item,
                              screenWidth,
                              screenHeight,
                            )),
                        if (widget.addButton)
                          _buildAddButton(context, screenWidth, screenHeight),
                      ],
                    ),
                  );
                },
                loading: () => Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: screenHeight * 0.035),
                      child: Center(child: ColorLoader3()),
                    ),
                error: (err, stack) => Column(
                      children: [
                        Container(
                          // height: double.minPositive,
                          // color: Colors.red.withOpacity(0.1),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: screenHeight * 0.035),
                            child: Center(
                              child: _errorWidget(context, err, screenHeight),
                            ),
                          ),
                        ),
                      ],
                    ))
          ],
        ),
      ),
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
            textScaler: TextScaler.linear(
              Utils.textScaleFactor(context), // your existing method
            ),
            // textScaleFactor: Utils.textScaleFactor(context),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              StringsUtil.VIEW_ALL,
              style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400, fontSizeViewAll),
              textScaler: TextScaler.linear(
                Utils.textScaleFactor(context), // your existing method
              ),
              // textScaleFactor: Utils.textScaleFactor(context),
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
                  screenWidth * 0.050,
                ),
                textScaler: TextScaler.linear(
                  Utils.textScaleFactor(context), // your existing method
                ),
              ),
              Text(
                "/ Tank ${item.tank ?? 'N/A'}",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  screenWidth * 0.035,
                ),
                textScaler: TextScaler.linear(
                  Utils.textScaleFactor(context), // your existing method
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
            textScaler: TextScaler.linear(
              Utils.textScaleFactor(context), // your existing method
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
            textScaler: TextScaler.linear(
              Utils.textScaleFactor(context), // your existing method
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
            textScaler: TextScaler.linear(
              Utils.textScaleFactor(context), // your existing method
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
