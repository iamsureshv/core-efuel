import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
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
    final params = jsonEncode({
      'petrolPumpId': widget.petrolPumpId,
      'partUrl': NetworkUrl.totalFuelRevenueUrl,
    });

    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, "Fuel Stock", () {
          NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
        }),
        fuelStockLevel.when(
          data: (stockList) {
            final fuelList = stockList.fuelStockList;
            if (fuelList == null || fuelList.isEmpty) {
              return _noDataMessage(context, "No fuel stock data available");
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
              child: Row(
                children: [
                  ...fuelList.map((item) => _buildStockCard(context, item)),
                  if (widget.addButton) _buildAddButton(context),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => _errorWidget(context, err),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24)),
        GestureDetector(
          onTap: onTap,
          child: Text("View All",
              style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
        ),
      ],
    );
  }

  Widget _buildStockCard(BuildContext context, dynamic item) {
    return Container(
      width: Constant.CONTAINER_SIZE_150,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(12),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${item.fuelType ?? 'N/A'} / Tank ${item.tank ?? 'N/A'}",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, 16)),
          const SizedBox(height: 6),
          Text("${item.tankCapacity ?? 0} ${item.uom ?? ''}",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, 20)),
        ],
      ),
    );
  }

  Widget _noDataMessage(BuildContext context, String message) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(message,
              style: AppStyles.customTextStyle(
                  context, Constant.BLACK_SECONDARY, FontWeight.w500, 20)),
        ),
      );

  Widget _errorWidget(BuildContext context, Object err) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text("$err",
              style: AppStyles.customTextStyle(
                  context, Constant.RED_PRIMARY, FontWeight.w500, 16)),
        ),
      );

  Widget _buildAddButton(context) => Container(
        width: Constant.CONTAINER_SIZE_150,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppStyles.cardContainerDecoration(context),
        child: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
      );
}
