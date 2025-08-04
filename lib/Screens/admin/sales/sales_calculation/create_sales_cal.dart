import 'package:efuelsoft/Screens/admin/sales/sales_calculation/closing_volume_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_sale_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/create_sales_calculation_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateSalesCalculationPage extends ConsumerStatefulWidget {
  const CreateSalesCalculationPage(
      {super.key,
      required this.isEdit,
      required this.openingBalance,
      this.saleDate,
      this.saleId});

  final bool isEdit;
  final String? saleDate;
  final String? saleId;
  final String openingBalance;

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
    final double offset = selectedTabIndex * 120.0;
    _scrollController.animateTo(offset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Utils.showCustomDialogueBox(
          context: context,
          title: StringsUtil.UNDO_HEADER,
          message: StringsUtil.UNDO_MESSAGE,
          onConfirm: () {
            Future.delayed(const Duration(milliseconds: 50), () {
              NavUtil.onBackPressed(context);
            });
          },
        );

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
            onPressed: () => Utils.showCustomDialogueBox(
              context: context,
              title: StringsUtil.UNDO_HEADER,
              message: StringsUtil.UNDO_MESSAGE,
              onConfirm: () {
                Future.delayed(const Duration(milliseconds: 50), () {
                  NavUtil.onBackPressed(context);
                });
              },
            ),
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
                            SizedBox(width: Constant.SIZE_10),
                            Text(widget.openingBalance ?? "",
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
                              color: Constant.GREYISH_BLUE,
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
                  children: [
                    CreateFuelsaleData(
                      saleDate: widget.saleDate,
                      isEdit: widget.isEdit,
                      openingBalance: widget.openingBalance,
                    ),
                    CreateNonFuelDetails(
                      saleDate: widget.saleDate,
                    ),
                    CreditDetailsTab(
                      saleDate: widget.saleDate,
                    ),
                    FuelAndExpenseScreen(
                      saleDate: widget.saleDate,
                    ),
                    SalesPaymentScreen(
                      isEdit: widget.isEdit,
                      saleDate: widget.saleDate,
                    ),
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
              onPressed: () async {
                final currentIndex = _mainTabController.index;

                // if (currentIndex == 0) {
                //   final isValid = await _validateDispensingUnitData(context);

                //   if (!isValid) {
                //     Utils.showToast(
                //         "Please complete all required fields before continuing.");
                //     return;
                //   }
                // }

                final nextIndex = currentIndex + 1;

                if (nextIndex < _mainTabController.length) {
                  setState(() {
                    currentTabIndex = nextIndex;
                  });
                  _mainTabController.animateTo(nextIndex);
                  _scrollToSelectedTab();
                } else {
                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "Closing Volume",
                    child: ClosingVolumeBottomSheet(
                        header: "Closing Volume",
                        isEdit: widget.isEdit,
                        saleId: widget.saleId,
                        saleDate: widget.saleDate,
                        openingBalance: widget.openingBalance),
                  );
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
                StringsUtil.CONTINUE_LABEL,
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

  Future<bool> _validateDispensingUnitData(BuildContext context) async {
    final provider = ref.read(salesCalculationProvider);
    final fuelSaleRequests = provider.fuelSaleRequests ?? [];

    if (fuelSaleRequests.isEmpty) {
      Utils.showToast("Please enter fuel sale details first.");
      return false;
    }

    for (var request in fuelSaleRequests) {
      final unit = request.dispensingUnit;

      final hasImage =
          request.receiptCopy != null && request.receiptCopy!.isNotEmpty;
      final hasDate = request.date != null && request.date!.isNotEmpty;
      final hasTime = request.time != null && request.time!.isNotEmpty;
      final readings = request.nozzleReadings;

      if (!hasImage) {
        Utils.showToast("Please upload receipt image for unit $unit");
        return false;
      }

      if (!hasDate) {
        Utils.showToast("Please select a date for unit $unit");
        return false;
      }

      if (!hasTime) {
        Utils.showToast("Please select a time for unit $unit");
        return false;
      }

      if (readings == null || readings.isEmpty) {
        Utils.showToast("Please enter nozzle readings for unit $unit");
        return false;
      }

      for (var reading in readings) {
        if (reading.closingReading == null || reading.closingReading == 0.0) {
          Utils.showToast(
              "Please enter valid closing reading for nozzle ${reading.nozzleId} in unit $unit");
          return false;
        }
      }
    }

    return true;
  }

  // Future<bool> _validateDispensingUnitData(BuildContext context) async {
  //   final provider = ref.read(salesCalculationProvider);
  //   final fuelSaleRequests = provider.fuelSaleRequests ?? [];

  //   for (var request in fuelSaleRequests) {
  //     final unit = request.dispensingUnit;

  //     final hasImage =
  //         request.receiptCopy != null && request.receiptCopy!.isNotEmpty;
  //     final hasDate = request.date != null && request.date!.isNotEmpty;
  //     final hasTime = request.time != null && request.time!.isNotEmpty;

  //     final readings = request.nozzleReadings;

  //     if (!hasImage || !hasDate || !hasTime || readings!.isEmpty) {
  //       return false;
  //     }

  //     for (var reading in readings) {
  //       if (reading.closingReading == null ||
  //           reading.cumulativeVolume == null ||
  //           reading.closingReading! <= 0 ||
  //           reading.cumulativeVolume! <= 0) {
  //         return false;
  //       }
  //     }
  //   }

  //   return true;
  // }
}
