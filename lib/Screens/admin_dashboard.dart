import 'dart:convert';

import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/Screens/admin/profile/login_user_profile.dart';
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
import 'package:efuelsoft/widgets/dotted_horizontal_line.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';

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
              NavUtil.navigateToPushScreen(
                  context, const LoginUserProfileScreen());
            },
            child: const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage("assets/Ellipse 15.png"),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                  context, const AdminNotificationScreen());
            },
            child: SvgPicture.asset(
              ImageAndSvgUtils.NOTIFICATION_SVG,
              color: Constant.WHITE_PRIMARY,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Scaffold(
        key: _scaffoldKey,
        drawer: DrawerScreen(buildRef: ref),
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
                      const SizedBox(height: 10),
                      _buildFeatureButtons(context),
                      const SizedBox(height: 16),
                      _buildfuelStockSection(
                        context,
                        "Fuel Stock",
                        addButton: true,
                      ),
                      // const SizedBox(height: 12),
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
          padding: EdgeInsets.symmetric(
              horizontal: cardPadding, vertical: Constant.SIZE_02),
          decoration: AppStyles.loginContainer(context),
          child: Column(
            children: [
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              _buildToggleButtons(context, selectedView),
              Expanded(
                child: totalFuelRevenueDetails.when(
                  data: (revenueData) {
                    final revenueModel = revenueData.revenue;

                    // Extract based on selected view
                    num? totalRevenue;
                    num? totalVolume;
                    num? todayOpeningBalance;

                    if (selectedView == 'Month') {
                      totalRevenue = revenueModel?.month?.totalRevenue;
                      totalVolume = revenueModel?.month?.totalVolume;
                    } else if (selectedView == 'Week') {
                      totalRevenue = revenueModel?.week?.totalRevenue;
                      totalVolume = revenueModel?.week?.totalVolume;
                    } else {
                      totalRevenue = revenueModel?.today?.totalRevenue;
                      totalVolume = revenueModel?.today?.totalVolume;
                    }

                    // TodayOpeningBalance is available in the main revenue object, not in sub-objects
                    todayOpeningBalance = revenueModel?.todayOpeningBalance;

                    // Check if both values are null
                    final hasData = totalRevenue != null || totalVolume != null;

                    if (!hasData) {
                      return const Text("No data available.");
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.center,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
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
                                      totalRevenue?.toStringAsFixed(2) ??
                                          '0.00',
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
                            DottedVerticalDivider(
                              height: Constant.CONTAINER_SIZE_50,
                              width: Constant.SIZE_01,
                              spacing: Constant.SIZE_07,
                              color: Constant.GREYISH_BLUE,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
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
                                    "${totalVolume?.toStringAsFixed(2) ?? '0.00'} KL",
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
                        SizedBox(height: Constant.CONTAINER_SIZE_10),
                        Align(
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: Constant.CONTAINER_SIZE_150,
                            child: DottedHorizontalDivider(
                              height: Constant.SIZE_01,
                              spacing: Constant.CONTAINER_SIZE_10,
                              color: Constant.GREYISH_BLUE,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                "₹ ${todayOpeningBalance?.toStringAsFixed(2) ?? '0.00'}",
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
                    );
                  },
                  loading: () => Expanded(
                      child: _buildShimmerPlaceholder(context, textSize)),
                  error: (err, stack) => Center(
                    child: Padding(
                      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
                      child: Text(
                        "$err",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                        textAlign: TextAlign.center,
                      ),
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

  Widget _buildShimmerPlaceholder(BuildContext context, double textSize) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: textSize, width: 100, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(
                            height: textSize + 8,
                            width: 140,
                            color: Colors.white),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Container(
                            height: textSize, width: 100, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(
                            height: textSize + 8,
                            width: 120,
                            color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(height: 1, color: Colors.white, width: 150),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(height: textSize, width: 150, color: Colors.white),
                  Container(
                      height: textSize + 4, width: 80, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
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
            padding: EdgeInsets.symmetric(
                vertical: Constant.SIZE_05,
                horizontal: Constant.CONTAINER_SIZE_25),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color:
                      isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                  width: 1.0,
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
              height: Constant.CONTAINER_SIZE_70,
              width: Constant.CONTAINER_SIZE_75,
              decoration: BoxDecoration(
                color: feature['color']!,
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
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
                  icon: SvgPicture.asset(
                    feature['icon']!,
                    height: 28,
                    width: 28,
                  )),
            ),
            const SizedBox(height: 5),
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
        // SizedBox(height: Constant.SIZE_08),
        fuelStockLevel.when(
          data: (stockList) {
            final fuelList = stockList.fuelStockList;

            // If null or empty, show fallback message
            if (fuelList == null || fuelList.isEmpty) {
              return Padding(
                padding:
                    EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
                child: Center(
                    child: Text(
                  "No fuel stock data available",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                )),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  vertical: Constant.SIZE_08, horizontal: Constant.SIZE_02),
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...fuelList.map((item) {
                    final fuelType = item.fuelType ?? 'N/A';
                    final tank = item.tank?.toString() ?? 'N/A';
                    final tankCapacity = item.tankCapacity?.toString() ?? '0';
                    final uom = item.uom?.toString() ?? '0';

                    return Container(
                      // height: Constant.CONTAINER_SIZE_88,
                      width: Constant.CONTAINER_SIZE_150,
                      margin: EdgeInsets.only(right: Constant.SIZE_08),
                      padding: EdgeInsets.symmetric(
                          vertical: Constant.CONTAINER_SIZE_12,
                          horizontal: Constant.CONTAINER_SIZE_16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_20),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: Constant.SIZE_04)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "$fuelType / ",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                              Text(
                                "Tank $tank",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_12,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Constant.SIZE_06),
                          Text(
                            "$tankCapacity $uom",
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
                      height: Constant.CONTAINER_SIZE_100,
                      width: Constant.CONTAINER_SIZE_150,
                      margin:
                          EdgeInsets.only(right: Constant.CONTAINER_SIZE_12),
                      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: Constant.SIZE_04)
                        ],
                      ),
                      child: Icon(Icons.add,
                          color: Constant.GREEN_PRIMARY,
                          size: Constant.CONTAINER_SIZE_30),
                    ),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => SizedBox(
            height: Constant.CONTAINER_SIZE_100,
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
        ),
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
        nonFuelStocksAsync.when(
          data: (stockList) {
            final fuelList = stockList.nonFuelStockList;

            // If null or empty, show fallback message
            if (fuelList == null || fuelList.isEmpty) {
              return Padding(
                padding:
                    EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
                child: Center(
                    child: Text(
                  "No fuel stock data available",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                )),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  vertical: Constant.SIZE_08, horizontal: Constant.SIZE_02),
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...fuelList.expand<Widget>((item) {
                    final category = item.category ?? '';
                    final types = item.productType ?? [];

                    return types.map<Widget>((ptype) {
                      final productTypeName = ptype.productType ?? '';
                      final quantity = ptype.product?.isNotEmpty == true
                          ? ptype.product!.first.quantity?.toString() ?? '-'
                          : '-';

                      return Container(
                        width: Constant.CONTAINER_SIZE_150,
                        margin: EdgeInsets.only(right: Constant.SIZE_08),
                        padding: EdgeInsets.symmetric(
                            vertical: Constant.CONTAINER_SIZE_12,
                            horizontal: Constant.CONTAINER_SIZE_16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_20),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: Constant.SIZE_04)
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
                            SizedBox(height: Constant.SIZE_02),
                            Text(
                              productTypeName,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                            ),
                            SizedBox(height: Constant.SIZE_02),
                            Text(
                              double.tryParse(quantity)?.toInt().toString() ??
                                  '0',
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
                      height: Constant.CONTAINER_SIZE_115,
                      width: Constant.CONTAINER_SIZE_150,
                      margin:
                          EdgeInsets.only(right: Constant.CONTAINER_SIZE_12),
                      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: Constant.SIZE_04)
                        ],
                      ),
                      child: Icon(Icons.add,
                          color: Constant.GREEN_PRIMARY,
                          size: Constant.CONTAINER_SIZE_30),
                    ),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => SizedBox(
            height: Constant.CONTAINER_SIZE_100,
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
        ),
      ],
    );
  }
}
