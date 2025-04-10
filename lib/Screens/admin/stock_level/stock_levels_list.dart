import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

enum StockTab { currentStock, stockVariation }

class StockLevelsScreen extends ConsumerStatefulWidget {
  const StockLevelsScreen({super.key});

  @override
  ConsumerState<StockLevelsScreen> createState() => _StockLevelsScreenState();
}

class _StockLevelsScreenState extends ConsumerState<StockLevelsScreen> {
  StockTab selectedTab = StockTab.currentStock;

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
      floatingActionButton: FloatingActionButton(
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
            // isDismissible: false,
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
                ),
              );
            },
          );
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _buildCurrentStockTab(WidgetRef ref) {
    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(""));

    return fuelStockLevel.when(
      data: (stockList) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Fuel Stock Levels",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppStyles.listCardContainerDecoration(context),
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
                        "${(stock.stockLevel ?? 0.0).toStringAsFixed(2)} ${stock.uom ?? ""}",
                    quantity:
                        "${(stock.tankCapacity ?? 0.0).toStringAsFixed(2)} ${stock.uom ?? ""}",
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Non-fuel Stock",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const NonFuelStockGroupedView(),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}

class FuelCard extends StatelessWidget {
  final String title;
  final String capacity;
  final String value;
  final String quantity;

  const FuelCard(
      {super.key,
      required this.title,
      required this.capacity,
      required this.quantity,
      required this.value});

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
          const Positioned(
            top: 10,
            right: 10,
            child: Icon(Icons.more_vert, size: 18),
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

  @override
  Widget build(BuildContext context) {
    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(""));

    return nonFuelStocksAsync.when(
      data: (response) {
        final groupedData = response.nonFuelStockList;
        if (groupedData == null || groupedData.isEmpty) {
          return const Center(child: Text("No Data Found"));
        }

        final selectedCategory = groupedData[selectedCategoryIndex];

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
              decoration: AppStyles.listCardContainerDecoration(context),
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
                            quantity: product.quantity ?? 0,
                            price:
                                "₹ ${product.price?.toStringAsFixed(0) ?? '0'}",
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
  final int quantity;
  final String price;

  const NonFuelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.quantity,
    required this.price,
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
          const Positioned(
            top: 10,
            right: 10,
            child: Icon(Icons.more_vert, size: 18),
          ),
        ],
      ),
    );
  }
}
