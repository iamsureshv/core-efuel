import 'package:efuelsoft/Screens/admin/sales/sales_calculation/closing_volume_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_sale_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_payment_sale_calculation.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateSalesCalculationPage extends ConsumerStatefulWidget {
  @override
  _SalesCalculationPageState createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState
    extends ConsumerState<CreateSalesCalculationPage>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  int currentTabIndex = 0;
  final ScrollController _scrollController = ScrollController();

  final List<String> mainTabs = [
    "Fuel Sales",
    "Non-fuel Sales",
    "Credit",
    "Expense",
    "Payment"
  ];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _mainTabController.addListener(() {
      // Keep current index in sync
      setState(() {
        currentTabIndex = _mainTabController.index;
      });
    });
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // This function will automatically scroll the tabs when a new one is selected.
  void _scrollToSelectedTab() {
    final selectedTabIndex = _mainTabController.index;
    final double offset =
        selectedTabIndex * 120.0; // Adjust 120.0 based on your tab width
    _scrollController.animateTo(offset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_mainTabController.index > 0) {
          _mainTabController.animateTo(_mainTabController.index - 1);
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: CustomAppBar(
          title: "Create Sales Calculation",
          leading: IconButton(
            onPressed: () => NavUtil.onBackPressed(context),
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          backgroundColor: Constant.WHITE_SECONDARY,
          actions: [
            AnimatedBuilder(
              animation: _mainTabController,
              builder: (context, _) {
                return _mainTabController.index == 1
                    ? IconButton(
                        icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                        onPressed: () {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Add Non-fuel Sale",
                            child: const CreateNonFuelSaleBottomSheet(
                              header: "Add Non-fuel Sale",
                              isEdit: false,
                            ),
                          );
                        },
                      )
                    : const SizedBox.shrink();
              },
            ),
            SizedBox(width: Constant.SIZE_10),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  color: Constant.GREEN_SECONDARY,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Opening Balance",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_14)),
                        Row(
                          children: [
                            SvgPicture.asset("assets/svgs/rupee.svg",
                                width: 18, height: 18),
                            SizedBox(width: Constant.CONTAINER_SIZE_10),
                            Text("34000",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_20)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: Constant.SIZE_05),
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
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
              SizedBox(height: Constant.SIZE_05),
              Expanded(
                child: TabBarView(
                  controller: _mainTabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    CreateFuelsaleData(),
                    CreateNonFuelDetails(),
                    CreditDetailsTab(),
                    FuelAndExpenseScreen(),
                    SalesPaymentScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final currentIndex = _mainTabController.index;
                final nextIndex = currentIndex + 1;

                if (nextIndex < _mainTabController.length) {
                  setState(() {
                    currentTabIndex = nextIndex;
                  });
                  _mainTabController.animateTo(nextIndex);
                  _scrollToSelectedTab();
                } else {
                  // Utils.showAnimatedBottomDialog(
                  //   context: context,
                  //   header: "Closing Volume",
                  //   child: const ClossingVolumeBottomSheet(
                  //     header: "Closing Volume",
                  //     isEdit: false,
                  //   ),
                  // );

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "Closing Volume",
                    child: const ClosingVolumeBottomSheet(
                      header: "Closing Volume",
                      isEdit: false,
                    ),
                  );
                  // const ClossingVolumeBottomSheet();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Continue",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
