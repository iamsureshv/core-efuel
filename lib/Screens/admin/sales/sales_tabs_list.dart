import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/create_daily_sales_register.dart';
import 'package:efuelsoft/Screens/admin/sales/daily_sales_register_list.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/sale_calculation_list_tab.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selectImageProvider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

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
                builder: (context) =>
                    const DateRangeBottomSheet(screenFrom: "sales"),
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
                  color: Constant.TAB_COLOR,
                  borderRadius: BorderRadius.circular(25),
                ),
                // Container(
                //   margin: const EdgeInsets.symmetric(horizontal: 16),
                //   decoration: BoxDecoration(
                //     color: Colors.grey.shade200,
                //     borderRadius: BorderRadius.circular(25),
                //   ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: TextButton(
                          onPressed: () {
                            setState(() => selectedTab = StockTab.currentStock);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selectedTab == StockTab.currentStock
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
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = StockTab.stockVariation);
                          Utils.printLog(
                              " StockTab.stockVariation : ${selectedTab}");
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

              SizedBox(
                height: Constant.SIZE_10,
              ),

              // Tab content
              Expanded(
                child: selectedTab == StockTab.currentStock
                    ? const CurrentStockTab()
                    : const DailySalesRegisterScreen(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: selectedTab != StockTab.currentStock
          ? FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
              ),
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                ref.invalidate(fuelTypeImageProvider);
                selectedTab == StockTab.currentStock
                    ? {
                        ref.read(editnonfuelsaleCal.notifier).state = true,
                        // NavUtil.navigateToPushScreen(
                        //   context,
                        //   CreateSalesCalculationPage(
                        //     isEdit: false,
                        //     openingBalance:widget.
                        //   ),
                        // )
                      }
                    : NavUtil.navigateToPushScreen(
                        context,
                        const CreateDailySalesRegister(
                          isEdit: false,
                        ),
                      );
              },
              child: const Icon(Icons.add, size: 30),
            )
          : const SizedBox.shrink(),
    );
  }
}
