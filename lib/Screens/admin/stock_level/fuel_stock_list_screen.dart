import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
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
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      margin: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      height: Constant.CONTAINER_SIZE_100,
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
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_14),
      margin: EdgeInsets.all(Constant.CONTAINER_SIZE_14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 2,
        mainAxisSpacing: Constant.CONTAINER_SIZE_12,
        crossAxisSpacing: Constant.CONTAINER_SIZE_12,
        childAspectRatio: 1.7,
        physics: const NeverScrollableScrollPhysics(),
        children: stockList.map((stock) {
          final title = stock.fuelType ?? "N/A";

          final tankNo = "Tank ${stock.tank ?? "-"}";

          final capacity = "Tank ${stock.tankCapacity ?? "-"}";
          final value =
              "${(stock.currentStock ?? 0).toStringAsFixed(2)} ${stock.uom ?? ""}";
          final quantity =
              "${(stock.tankCapacity ?? 0).toStringAsFixed(0)} ${stock.uom ?? ""}";

          return FuelCard(
            title: title,
            tankNo: tankNo,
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
    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: AddStockLevelBottomSheet(
        selectedLeaveType: 'Fuel Stock',
        isEdit: true,
        fuelStock: stock,
      ),
    );
  }

  // void _confirmDelete(BuildContext context, WidgetRef ref, int? id) {
  //   if (id == null) return;

  //   Utils.showCustomDialogueBox(
  //     context: context,
  //     title: "Confirm Deletion?",
  //     message:
  //         "Are you sure you want to delete this? This action cannot be undone.",
  //     onConfirm: () async {

  //       ref.read(deleteStockLoadingProvider.notifier).state = true;

  //       try {
  //         final params = {"id": id, "fuelType": "Fuel"};
  //         final response = await ref.read(deleteApiProvider(params).future);

  //         final msg = response.message?.isNotEmpty == true
  //             ? response.message
  //             : response.error;

  //         if (msg != null && msg.isNotEmpty) {
  //           // ignore: use_build_context_synchronously
  //           Utils.showToasts(msg, context, ToastGravity.CENTER);
  //           ref.invalidate(getFuelStockLevelsProvider);
  //         }
  //       } catch (e) {
  //         Utils.printLog('Fuel Delete Error: $e');
  //         // ignore: use_build_context_synchronously
  //         Utils.showToasts("Delete failed", context, ToastGravity.CENTER);
  //       } finally {
  //         ref.read(deleteStockLoadingProvider.notifier).state = false;
  //       }
  //     },
  //   );
  // }

  void _confirmDelete(BuildContext context, WidgetRef ref, int? id) {
    if (id == null) return;

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: () async {
        try {
          ref.read(deleteStockLoadingProvider.notifier).state = true;

          final params = {"id": id, "fuelType": "Fuel"};
          final response = await ref.read(deleteApiProvider(params).future);

          final msg = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (msg != null && msg.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Utils.showToasts(msg, context, ToastGravity.CENTER);
              ref.invalidate(getFuelStockLevelsProvider);
              ref.read(deleteStockLoadingProvider.notifier).state = false;
            });
          }
        } catch (e) {
          Utils.printLog('Fuel Delete Error: $e');
          ref.read(deleteStockLoadingProvider.notifier).state = false;
        }
      },
    );
  }
}

class FuelCard extends StatelessWidget {
  final String title;
  final String tankNo;
  final String capacity;
  final String value;
  final String quantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const FuelCard({
    super.key,
    required this.title,
    required this.tankNo,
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
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
      ),
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: Constant.SIZE_08),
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
                    Expanded(
                      child: Text(
                        " / $tankNo",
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
                SizedBox(height: Constant.SIZE_04),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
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
                      Expanded(
                        child: Text(
                          " / $quantity",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -Constant.SIZE_05,
            top: -Constant.SIZE_10,
            child: Utils.buildPopupMenus(
              context: context,
              isShowIconVeritcal: true,
              color: Constant.GREEN_PRIMARY,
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
