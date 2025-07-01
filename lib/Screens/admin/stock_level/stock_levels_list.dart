import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/common/app_imports.dart';

enum StockTab { currentStock, stockVariation }

class StockLevelsScreen extends ConsumerStatefulWidget {
  const StockLevelsScreen({super.key});

  @override
  ConsumerState<StockLevelsScreen> createState() => _StockLevelsScreenState();
}

class _StockLevelsScreenState extends ConsumerState<StockLevelsScreen> {
  StockTab selectedTab = StockTab.currentStock;
  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Stock Levels",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = StockTab.currentStock);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: selectedTab == StockTab.currentStock
                              ? Constant.GREEN_PRIMARY
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Current stock',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == StockTab.currentStock
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = StockTab.stockVariation);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == StockTab.stockVariation
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Stock Variation',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == StockTab.stockVariation
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab content
              Expanded(
                child: selectedTab == StockTab.currentStock
                    ? _buildCurrentStockTab(ref)
                    : const StockVariationScreen(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: selectedTab == StockTab.currentStock
          ? FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
              ),
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  useSafeArea: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(Constant.CONTAINER_SIZE_20)),
                  ),
                  builder: (BuildContext context) {
                    return Padding(
                      padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: const AddStockLevelBottomSheet(
                        selectedLeaveType: '',
                        isEdit: false,
                      ),
                    );
                  },
                );
              },
              child: const Icon(Icons.add, size: 30),
            )
          : Container(),
    );
  }

  Widget _buildCurrentStockTab(WidgetRef ref) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allFuelStockUrl,
    });

    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(params));

    return Column(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              "Fuel Stock",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
          ),
        ),
        // Text(
        //   "Fuel Stock",
        //   style: AppStyles.customTextStyle(
        //     context,
        //     Constant.BLACK_PRIMARY,
        //     Constant.FONT_WEIGHT_600,
        //     Constant.CONTAINER_SIZE_24,
        //   ),
        // ),
        Container(
          child: fuelStockLevel.when(
            data: (stockList) {
              if (stockList.fuelStockList == null) {
                return Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.all(10),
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
                  ),
                );
              }
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: AppStyles.cardContainerDecoration(context),
                      child: GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.7,
                        physics: const NeverScrollableScrollPhysics(),
                        children: (stockList.fuelStockList ?? []).map((stock) {
                          return FuelCard(
                            title: stock.fuelType ?? "N/A",
                            capacity: "Tank ${stock.id ?? "-"}",
                            value:
                                "${(stock.currentStock ?? 0.0).toStringAsFixed(2)} ${stock.uom ?? ""}",
                            quantity:
                                "${(stock.tankCapacity ?? 0.0).toStringAsFixed(2)} ${stock.uom ?? ""}",
                            onEdit: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                useSafeArea: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(
                                          Constant.CONTAINER_SIZE_20)),
                                ),
                                builder: (BuildContext context) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom),
                                    child: AddStockLevelBottomSheet(
                                      selectedLeaveType: 'Fuel Stock',
                                      isEdit: true,
                                      fuelStock: stock,
                                    ),
                                  );
                                },
                              );
                            },
                            onRemove: () {
                              Utils.showCustomDialogueBox(
                                  context: context,
                                  title: "Confirm Deletion?",
                                  message:
                                      "Are you sure you want to delete this? This action cannot be undone.",
                                  onConfirm: () async {
                                    Utils.printLog("Delete button clicked");

                                    try {
                                      setState(() {
                                        _isLoading = true;
                                      });
                                      final params = {
                                        "id": stock.id,
                                        "fuelType": "Fuel"
                                      };
                                      Utils.printLog("Json Params $params");

                                      final responseData = await ref.read(
                                          deleteApiProvider(params).future);

                                      if (responseData != null) {
                                        String? message =
                                            responseData.message?.isNotEmpty ==
                                                    true
                                                ? responseData.message
                                                : responseData.error;

                                        Utils.printLog(
                                            "Final Message: $message");

                                        if (message != null &&
                                            message.isNotEmpty) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            Utils.showToasts(message, context,
                                                ToastGravity.CENTER);
                                            ref.invalidate(
                                                getFuelStockLevelsProvider);
                                          });
                                        }

                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                        // // ignore: use_build_context_synchronously
                                        // NavUtil.onBackPressed(context);
                                      } else {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                    } catch (e) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                      Utils.printLog(
                                          'Error in Deletion button onPressed: $e');
                                    }
                                  });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (err, stack) => Center(child: Text("Error: $err")),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              "Non-fuel Stock",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const NonFuelStockGroupedView(),
      ],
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

class NonFuelStockGroupedView extends ConsumerStatefulWidget {
  const NonFuelStockGroupedView({super.key});

  @override
  ConsumerState<NonFuelStockGroupedView> createState() =>
      _NonFuelStockGroupedViewState();
}

class _NonFuelStockGroupedViewState
    extends ConsumerState<NonFuelStockGroupedView> {
  int selectedCategoryIndex = 0;
  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allNonFuelStockUrl,
    });
    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(params));

    return nonFuelStocksAsync.when(
      data: (response) {
        final groupedData = response.nonFuelStockList;
        if (groupedData == null || groupedData.isEmpty) {
          return const Center(child: Text("No Data Found"));
        }
        final safeIndex = selectedCategoryIndex >= groupedData.length
            ? 0
            : selectedCategoryIndex;
        final selectedCategory = groupedData[safeIndex];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: groupedData.length,
                itemBuilder: (context, index) {
                  final isSelected = index == selectedCategoryIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategoryIndex = index;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        padding: const EdgeInsets.only(top: 10),
                        margin: EdgeInsets.zero,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: isSelected
                                  ? Constant.BLACK_PRIMARY
                                  : Constant.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          groupedData[index].category ?? "",
                          style: AppStyles.customTextStyle(
                            context,
                            isSelected
                                ? Constant.BLACK_PRIMARY
                                : Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_18,
                          ).copyWith(
                            height: 1.0, // Tighter line height
                          ),
                          textAlign: TextAlign.center,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: selectedCategory.productType!.map((productType) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.5,
                        children: productType.product!.map((product) {
                          return NonFuelCard(
                            title: productType.productType ?? "",
                            subtitle: product.productName ?? "",
                            quantity: product.quantity ?? 0.0,
                            price:
                                "₹ ${product.price?.toStringAsFixed(0) ?? '0'}",
                            onEdit: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                useSafeArea: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(
                                          Constant.CONTAINER_SIZE_20)),
                                ),
                                builder: (BuildContext context) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom),
                                    child: AddStockLevelBottomSheet(
                                        selectedLeaveType: 'Non-fuel Stock',
                                        isEdit: true,
                                        nonFuelStock: product),
                                  );
                                },
                              );
                              // Handle edit logic
                            },
                            onRemove: () {
                              Utils.showCustomDialogueBox(
                                context: context,
                                title: "Confirm Deletion?",
                                message:
                                    "Are you sure you want to delete this? This action cannot be undone.",
                                onConfirm: () async {
                                  Utils.printLog("Delete button clicked");

                                  try {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    final params = {
                                      "id": product.id!,
                                      "fuelType": "Non-fuel"
                                    };
                                    Utils.printLog("Json Params $params");

                                    final responseData = await ref
                                        .read(deleteApiProvider(params).future);

                                    if (responseData != null) {
                                      String? message =
                                          responseData.message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error;

                                      Utils.printLog("Final Message: $message");

                                      if (message != null &&
                                          message.isNotEmpty) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          Utils.showToasts(message, context,
                                              ToastGravity.CENTER);
                                          ref.invalidate(
                                              getNonFuelStockLevelsProvider);
                                        });
                                      }

                                      if (mounted) {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                      // // ignore: use_build_context_synchronously
                                      // NavUtil.onBackPressed(context);
                                    } else {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }
                                  } catch (e) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    Utils.printLog(
                                        'Error in Deletion button onPressed: $e');
                                  }
                                },
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (err, stack) => Center(
        child: Text("Error: $err"),
      ),
    );
  }
}

class NonFuelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double quantity;
  final String price;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const NonFuelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.quantity,
    required this.price,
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
                  subtitle,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      quantity.toString(),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    Text(
                      price,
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
              color: Constant.BLACK_PRIMARY,
              context: context,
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
