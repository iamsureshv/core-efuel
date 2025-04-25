import 'dart:convert';

import 'package:efuelsoft/Screens/admin/purchase/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/Screens/admin/sales/daily_sales_register_list.dart';
import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

enum StockTab { currentStock, stockVariation }

class SalesListTabScreen extends ConsumerStatefulWidget {
  const SalesListTabScreen({super.key});

  @override
  ConsumerState<SalesListTabScreen> createState() => _SalesListTabScreenState();
}

class _SalesListTabScreenState extends ConsumerState<SalesListTabScreen> {
  StockTab selectedTab = StockTab.currentStock;
  bool _isLoading = false;

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () =>
              NavUtil.navigateToPushScreen(context, DashboardScreen()),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Sales",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                isScrollControlled: true,
                builder: (context) => const DateRangeBottomSheet(screenFrom :"sales"),
              );
            },
          ),
        ],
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
                          'Sales Calculation',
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
                          'Daily Sales Register',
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

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: Constant.CONTAINER_SIZE_50,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: months.length + 1,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final selectedMonth =
                              ref.watch(selectedMonthProvider);

                          bool isAllSelected =
                              index == 0 && selectedMonth == "All";
                          bool isSelected =
                              index > 0 && selectedMonth == months[index - 1];

                          return GestureDetector(
                            onTap: () {
                              ref.read(selectedMonthProvider.notifier).state =
                                  index == 0 ? "All" : months[index - 1];
                            },
                            child: Container(
                              height: Constant.CONTAINER_SIZE_40,
                              margin: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: isAllSelected || isSelected
                                        ? Constant.GREEN_PRIMARY
                                        : Constant.transparent,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  index == 0 ? "All" : months[index - 1],
                                  style: AppStyles.customTextStyle(
                                    context,
                                    (isAllSelected || isSelected)
                                        ? Constant.GREEN_PRIMARY
                                        : Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),

              // Tab content
              Expanded(
                child: selectedTab == StockTab.currentStock
                    ? _buildCurrentStockTab(ref)
                    : const DailySalesRegisterScreen(),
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
          NavUtil.navigateToPushScreen(
              context,
              const CreateDailySalesRegister(
                isEdit: false,
              ));
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _buildCurrentStockTab(
    WidgetRef ref,
  ) {
    var params = jsonEncode({
      'year': "2025",
      'id': "33",
      'partUrl': "efuel/nonFuelSale/dates",
    });

    final sales = ref.watch(getSalesCalculationProvider(params));
    final selectedMonth = ref.watch(selectedMonthProvider);

    return sales.when(
      data: (data) {
        debugPrint("fuelCreditDetails data: $data");

        Map<String, List<Map<String, String>>> fullList = {};

        if (data.allDateWithMonth != null) {
          var monthItem = data.allDateWithMonth!;
          if (monthItem.month != null && monthItem.dateList != null) {
            fullList[monthItem.month!] = monthItem.dateList!.map((dateObj) {
              return {"date": dateObj.date ?? ""};
            }).toList();
          }
        }

        Map<String, List<Map<String, String>>> filteredData = {};
        if (selectedMonth == "All") {
          filteredData = fullList;
        } else {
          String formattedMonth = "$selectedMonth 2025";
          if (fullList.containsKey(formattedMonth)) {
            filteredData[formattedMonth] = fullList[formattedMonth]!;
          }
        }

        if (filteredData.isEmpty) {
          return Center(
            child: Text(
              "No Data Found",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_18),
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredData.keys.length,
          padding: EdgeInsets.only(top: Constant.SIZE_08, left: 5, right: 5),
          itemBuilder: (context, monthIndex) {
            String month = filteredData.keys.elementAt(monthIndex);
            List<Map<String, String>> salesList = filteredData[month]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  decoration:
                      AppStyles.listCardHeaderContainerDecoration(context),
                  padding: const EdgeInsets.all(12),
                  margin: EdgeInsets.symmetric(
                      vertical: Constant.SIZE_05, horizontal: 8),
                  child: Text(
                    month,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ),
                ...salesList.map((sale) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: 4.0, horizontal: Constant.SIZE_08),
                    child: GestureDetector(
                      onTap: () {
                        ref.invalidate(getNonFuelSaleProvider);
                      },
                      child: Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        child: ListTile(
                          title: Text(
                            sale['date']!,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                          subtitle: Text(
                            sale['managerName'] ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                          trailing: SvgPicture.asset(
                              ImageAndSvgUtils.ARROW_FORWARD_IOS),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, stackTrace) => Center(
        child: Text(
          "Error loading data",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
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
            right: 10,
            top: 4,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, size: 18),
              onSelected: (String result) {
                if (result == 'edit') {
                  onEdit();
                } else if (result == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem<String>(
                  value: 'remove',
                  child: Text('Remove'),
                ),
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
  final int quantity;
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
            right: 10,
            top: 4,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, size: 18),
              onSelected: (String result) {
                if (result == 'edit') {
                  onEdit();
                } else if (result == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem<String>(
                  value: 'remove',
                  child: Text('Remove'),
                ),
              ],
            ),
          ),
          // const Positioned(
          //   top: 10,
          //   right: 10,
          //   child: Icon(Icons.more_vert, size: 18),
          // ),
        ],
      ),
    );
  }
}
