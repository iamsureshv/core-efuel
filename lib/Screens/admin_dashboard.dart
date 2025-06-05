import 'dart:convert';

import 'package:efuelsoft/Screens/admin/profile/login_user_profile.dart';
import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employees_list.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/dotted_horizontal_line.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends ConsumerState<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Map<String, dynamic>> featureItems = [
    {
      'icon': ImageAndSvgUtils.DENSITY_SVG,
      'label': 'Density',
      'color': Color(0xFFCBDBFF)
    },
    {
      'icon': ImageAndSvgUtils.SALES_SVG,
      'label': 'Sales',
      'color': Color(0xFFFFF1CB)
    },
    {
      'icon': ImageAndSvgUtils.STOCK_SVG,
      'label': 'Stock',
      'color': Color(0xFFCBEAFF)
    },
    {
      'icon': ImageAndSvgUtils.APPROVALS_SVG,
      'label': 'Approval',
      'color': Color(0xFFFFE1CB)
    },
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData();
    });

    Utils.getDeviceToken();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            if (_scaffoldKey.currentState!.isDrawerOpen == false) {
              _scaffoldKey.currentState!.openDrawer();
            } else {
              _scaffoldKey.currentState!.openEndDrawer();
            }
          },
        ),
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.GREEN_PRIMARY,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "LOGO",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            FontWeight.w700,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () async {
              NavUtil.navigateToPushScreen(context, LoginUserProfileScreen());
            },
            child: const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage("assets/Ellipse 15.png"),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(context, AdminNotificationScreen());
            },
            child: SvgPicture.asset(
              ImageAndSvgUtils.NOTIFICATION_SVG,
              color: Constant.WHITE_PRIMARY,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      // body: Scaffold(
      //   key: _scaffoldKey,
      //   drawer: DrawerScreen(buildRef: ref),
      //   body: Container(
      //     height: screenHeight,
      //     color: Constant.WHITE_SECONDARY,
      //     child: Column(
      //       children: [
      //         SizedBox(
      //           height: screenHeight * 0.22,
      //           child: Stack(
      //             children: [
      //               Container(
      //                 height: screenHeight * 0.13,
      //                 decoration: const BoxDecoration(
      //                   color: Constant.GREEN_PRIMARY,
      //                 ),
      //               ),
      //               Positioned(
      //                 bottom: 0,
      //                 left: 16,
      //                 right: 16,
      //                 top: 2,
      //                 child: _buildRevenueCard(context),
      //               ),
      //             ],
      //           ),
      //         ),
      //         SingleChildScrollView(
      //           child: Padding(
      //             padding: const EdgeInsets.all(16.0),
      //             child: Column(
      //               crossAxisAlignment: CrossAxisAlignment.start,
      //               children: [
      //                 _buildFeatureButtons(context),
      //                 const SizedBox(height: 16),
      //                 _buildfuelStockSection(
      //                   context,
      //                   "Fuel Stock Levels",
      //                   addButton: true,
      //                 ),
      //                 const SizedBox(height: 16),
      //                 _buildStockSection(
      //                   context,
      //                   "Non-fuel Stock",
      //                   addButton: true,
      //                 ),
      //               ],
      //             ),
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            // Fixed non-scrollable top section
            SizedBox(
              height: screenHeight * 0.22,
              child: Stack(
                children: [
                  Container(
                    height: screenHeight * 0.13,
                    decoration: const BoxDecoration(
                      color: Constant.GREEN_PRIMARY,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 16,
                    right: 16,
                    top: 2,
                    child: _buildRevenueCard(context),
                  ),
                ],
              ),
            ),

            // Scrollable content below
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFeatureButtons(context),
                    const SizedBox(height: 16),
                    _buildfuelStockSection(
                      context,
                      "Fuel Stock Levels",
                      addButton: true,
                    ),
                    const SizedBox(height: 16),
                    _buildStockSection(
                      context,
                      "Non-fuel Stock",
                      addButton: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(0, ref, context),
    );
  }

  final revenueViewTypeProvider = StateProvider<String>((ref) => 'Month');

  Widget _buildRevenueCard(BuildContext context) {
    final selectedView = ref.watch(revenueViewTypeProvider);
    var params = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.totalFuelRevenueUrl,
    });

    final totalFuelRevenueDetails = ref.watch(getTotalRevenueProvider(params));

    return LayoutBuilder(
      builder: (context, constraints) {
        double cardPadding = constraints.maxWidth < 400 ? 12.0 : 24.0;
        double textSize = constraints.maxWidth < 400 ? 14.0 : 16.0;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: cardPadding, vertical: 2),
          decoration: AppStyles.loginContainer(context),
          child: Column(
            children: [
              _buildToggleButtons(context, selectedView),
              const SizedBox(height: 8),
              totalFuelRevenueDetails.when(
                data: (revenueData) {
                  final revenue = selectedView == 'Month'
                      ? revenueData.revenue?.month
                      : selectedView == 'Week'
                          ? revenueData.revenue?.week
                          : revenueData.revenue?.today;

                  return revenue != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "₹ Total Revenue",
                                          style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_SECONDARY,
                                              Constant.FONT_WEIGHT_500,
                                              textSize),
                                        ),
                                        Text(
                                          revenue.totalRevenue.toString(),
                                          style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_600,
                                              textSize + 8),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const DottedVerticalDivider(
                                  height: 50,
                                  width: 1,
                                  spacing: 7,
                                  color: Constant.GREYISH_BLUE,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        "⛽ Total Fuel Sales",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_500,
                                            textSize),
                                      ),
                                      Text(
                                        revenue.totalVolume.toString(),
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_600,
                                            textSize + 8),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            const Align(
                              alignment: Alignment.center,
                              child: SizedBox(
                                width: 150,
                                child: DottedHorizontalDivider(
                                  height: 1,
                                  spacing: 10,
                                  color: Constant.GREYISH_BLUE,
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Today’s Opening Balance",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_500,
                                        textSize),
                                  ),
                                  Text(
                                    "₹ 34,500",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        textSize + 4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const Text("No data available.");
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, stack) => Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    "Error: $err",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleButtons(BuildContext context, String selectedView) {
    final options = ['Month', 'Week', 'Day'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: options.map((option) {
        final isSelected = selectedView == option;
        return GestureDetector(
          onTap: () =>
              ref.read(revenueViewTypeProvider.notifier).state = option,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color:
                      isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                  width: 2.0,
                ),
              ),
            ),
            child: Text(
              option,
              style: AppStyles.customTextStyle(
                context,
                isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_12,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFeatureButtons(context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: featureItems.map((feature) {
        return Column(
          children: [
            Container(
              height: 60,
              width: 67.75,
              decoration: BoxDecoration(
                color: feature['color']!,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                  onPressed: () {
                    ref.invalidate(getCreditAndSalaryApprovalListProvider);

                    if (feature['label']! == "Density") {
                      NavUtil.navigateToPushScreen(
                          context, const RegisteredDensityList());
                    } else if (feature['label']! == "Stock") {
                      NavUtil.navigateToPushScreen(
                          context, const StockLevelsScreen());
                    } else if (feature['label']! == "Sales") {
                      NavUtil.navigateToPushScreen(
                          context, const SalesListTabScreen());
                    } else {
                      NavUtil.navigateToPushScreen(
                          context, const AdminApprovalScreen());
                    }
                  },
                  icon: SvgPicture.asset(feature['icon']!)),
            ),
            const SizedBox(height: 8),
            Text(
              feature['label']!,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildfuelStockSection(
    BuildContext context,
    String title, {
    bool addButton = false,
  }) {
    final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(""));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
            Text(
              "View All",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        fuelStockLevel.when(
          data: (stockList) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...stockList.fuelStockList!.map((item) {
                  return Container(
                    height: 100,
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4)
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "${item.fuelType ?? ''} / ",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                            Text(
                              item.tank.toString() ?? '',
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_12,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: Constant.SIZE_06,
                        ),
                        Text(
                          item.tankCapacity.toString() ?? '',
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                if (addButton)
                  Container(
                    height: 100,
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4)
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.green, size: 30),
                  ),
              ],
            ),
          ),
          loading: () => Center(
            child: ColorLoader3(),
          ),
          error: (err, stack) => SizedBox(
            height: 100,
            child: Center(
              child: Text(
                "$err",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildStockSection(
    BuildContext context,
    String title, {
    bool addButton = false,
  }) {
    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(""));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
            Text(
              "View All",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        nonFuelStocksAsync.when(
          data: (stockList) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...?stockList.nonFuelStockList?.expand<Widget>((item) {
                  final category = item.category ?? '';
                  final types = item.productType ?? [];

                  return types.map<Widget>((ptype) {
                    final productTypeName = ptype.productType ?? '';
                    final quantity = ptype.product?.isNotEmpty == true
                        ? ptype.product!.first.quantity?.toString() ?? '-'
                        : '-';

                    return Container(
                      height: 115,
                      width: 150,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 4)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            productTypeName,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            quantity,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ],
                      ),
                    );
                  });
                }).toList(),
                if (addButton)
                  Container(
                    height: 115,
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4)
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.green, size: 30),
                  ),
              ],
            ),
          ),
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => SizedBox(
            height: 100,
            child: Center(
                child: Text(
              "$err",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20,
              ),
            )),
          ),
        ),
      ],
    );
  }
}
