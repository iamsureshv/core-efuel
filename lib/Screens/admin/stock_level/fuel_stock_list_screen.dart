import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class FuelStockGroupedView extends ConsumerWidget {
  final int petrolPumpId;

  const FuelStockGroupedView({
    super.key,
    required this.petrolPumpId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allFuelStockUrl,
    });

    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

    return fuelStockLevel.when(
      data: (stockList) {
        final stocks = stockList.fuelStockList ?? [];
        if (stocks.isEmpty) {
          return _noDataWidget(context);
        }

        return _fuelGrid(context, ref, stocks);
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }

  Widget _noDataWidget(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      height: 100,
      decoration: AppStyles.cardContainerDecoration(context),
      child: Center(
        child: Text(
          "No Fuel Stock Available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
    );
  }

  Widget _fuelGrid(
    BuildContext context,
    WidgetRef ref,
    List<FuelStockList> stockList,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.all(14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 2,
        mainAxisSpacing: 4,
        crossAxisSpacing: 10,
        childAspectRatio: 1.7,
        physics: const NeverScrollableScrollPhysics(),
        children: stockList.map((stock) {
          final title = stock.fuelType ?? "N/A";
          final capacity = "Tank ${stock.tankCapacity ?? "-"}";
          final value =
              "${(stock.currentStock ?? 0).toStringAsFixed(2)} ${stock.uom ?? ""}";
          final quantity =
              "${(stock.tankCapacity ?? 0).toStringAsFixed(2)} ${stock.uom ?? ""}";

          return FuelCard(
            title: title,
            capacity: capacity,
            value: value,
            quantity: quantity,
            onEdit: () => _openBottomSheet(context, stock),
            onRemove: () => _confirmDelete(context, ref, stock.id),
          );
        }).toList(),
      ),
    );
  }

  void _openBottomSheet(BuildContext context, FuelStockList stock) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_20),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddStockLevelBottomSheet(
          selectedLeaveType: 'Fuel Stock',
          isEdit: true,
          fuelStock: stock,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, int? id) {
    if (id == null) return;

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: () async {
        try {
          final params = {"id": id, "fuelType": "Fuel"};
          final response = await ref.read(deleteApiProvider(params).future);

          final msg = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (msg != null && msg.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Utils.showToasts(msg, context, ToastGravity.CENTER);
              ref.invalidate(getFuelStockLevelsProvider);
            });
          }
        } catch (e) {
          Utils.printLog('Fuel Delete Error: $e');
        }
      },
    );
  }
}

class FuelCard extends StatelessWidget {
  final String title;
  final String capacity;
  final String value;
  final String quantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const FuelCard({
    super.key,
    required this.title,
    required this.capacity,
    required this.quantity,
    required this.value,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      title,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                    Text(
                      " / $capacity",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      value,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    Text(
                      " / $quantity",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Utils.buildPopupMenus(
              context: context,
              isShowIconVeritcal: true,
              color: Constant.BLACK_PRIMARY,
              menuItems: [
                PopupMenuEntryData(
                  label: 'Edit',
                  iconAsset: ImageAndSvgUtils.EDIT_SVG,
                  value: 'edit',
                  onTap: () {
                    onEdit();
                  },
                ),
                PopupMenuEntryData(
                  label: 'Remove',
                  iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                  value: 'remove',
                  onTap: () {
                    onRemove();
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
