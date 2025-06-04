import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_fuelSale_data.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_payment_sale_calculation.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class SaleCalculationPreview extends ConsumerStatefulWidget {
  const SaleCalculationPreview({super.key});

  @override
  _SalesCalculationPageState createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState extends ConsumerState<SaleCalculationPreview>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  int currentTabIndex = 0;

  late TabController _mainTabController;
  late TabController _subTabController;
  late TextEditingController uomController;
  String? productCategory;
  String? productName;
  String? productType;
  String? paymentType;
  final List<String> mainTabs = [
    "Fuel Sales",
    "Non-fuel Sales",
    "Credit",
    "Expense",
    "Payment"
  ];
  final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _subTabController = TabController(length: subTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _subTabController.dispose();
    super.dispose();
  }

  
  // This function will automatically scroll the tabs when a new one is selected.
  void _scrollToSelectedTab() {
    final selectedTabIndex = _mainTabController.index;
    final double offset =
        selectedTabIndex * 120.0; // Adjust 120.0 based on your tab width
    _scrollController.animateTo(offset,
        duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('11/10/2024',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24)),
            Text('Manager Name',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Opening Balance',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14)),
            SizedBox(
              height: Constant.SIZE_06,
            ),
            Text('30,000',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18)),
          ]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Create Sales Calculation",
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======== Main Tabs ========
          // _buildHeader(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              color: Constant.GREEN_SECONDARY,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Opening Balance",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_14),
                    ),
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/svgs/rupee.svg",
                          width: 18,
                          height: 18,
                        ),
                        SizedBox(
                          width: Constant.CONTAINER_SIZE_10,
                        ),
                        Text(
                          "34000",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: Constant.CONTAINER_SIZE_10,
          ),
          // Container(
          //   color: Colors.white,
          //   child: Padding(
          //     padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //     child: TabBar(
          //       controller: _mainTabController,
          //       isScrollable: true,
          //       dividerHeight: 0,
          //       tabAlignment: TabAlignment.start,
          //       indicator: BoxDecoration(
          //         color: Constant.BLACK_SECONDARY,
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //       indicatorSize: TabBarIndicatorSize.tab,
          //       indicatorPadding: EdgeInsets.zero,
          //       labelPadding: EdgeInsets.symmetric(horizontal: 3),
          //       labelColor: Constant.WHITE_PRIMARY,
          //       unselectedLabelColor: Constant.BLACK_SECONDARY,
          //       padding: EdgeInsets.zero,
          //       tabs: mainTabs.map((section) {
          //         return SizedBox(
          //           height: 40,
          //           child: Container(
          //             decoration: BoxDecoration(
          //               border: Border.all(
          //                   width: 1, color: Constant.BLACK_SECONDARY),
          //               borderRadius: BorderRadius.circular(8),
          //             ),
          //             child: Center(
          //               child: Padding(
          //                 padding: const EdgeInsets.symmetric(horizontal: 12.0),
          //                 child: Text(
          //                   section,
          //                   style: TextStyle(
          //                       fontSize: 14, fontWeight: FontWeight.w500),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         );
          //       }).toList(),
          //     ),
          //   ),
          // ),

          // Scrollable Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(mainTabs.length, (index) {
                  final isSelected = _mainTabController.index == index;
                  final isClickable = index <= currentTabIndex;

                  return GestureDetector(
                    onTap: () {
                      if (isClickable) {
                        _mainTabController.animateTo(index);
                        _scrollToSelectedTab();
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      height: 40,
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Constant.BLACK_PRIMARY
                            : Constant.transparent,
                        border: Border.all(
                          color: const Color(0xFFC6C6C6),
                          width: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          mainTabs[index],
                          style: AppStyles.customTextStyle(
                              context,
                              isSelected
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: TabBarView(
              controller: _mainTabController,
              children: [
                CreateFuelsaleData(),
                CreateNonFuelDetails(),
                CreditDetailsTab(),
                FuelAndExpenseScreen(),
                SalesPaymentForm(),
                // SalesSummaryReporttab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
