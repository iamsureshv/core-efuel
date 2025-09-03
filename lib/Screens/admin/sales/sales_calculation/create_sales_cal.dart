import 'package:efuelsoft/Screens/admin/sales/sales_calculation/closing_volume_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_sale_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/common/app_imports.dart';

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
          title: widget.isEdit
              ? "Edit Sales Calculation"
              : "Create Sales Calculation",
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

                if (currentIndex == 0) {
                  final isValid = await _validateDispensingUnitData(context);

                  if (!isValid) {
                    Utils.showToasts(
                      "Please complete all required fields before continuing.",
                      context,
                      ToastGravity.CENTER,
                    );
                    return;
                  }
                } else if (currentIndex == 4) {
                  final isValid = validatePaymentData(context);

                  if (!isValid) {
                    return; // Stop navigation
                  }
                }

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

//   Future<bool> _validateDispensingUnitData(BuildContext context) async {
//     final provider = ref.read(salesCalculationProvider);
//     final fuelSaleRequests = provider.fuelSaleRequests ?? [];
//     final expectedNozzleIds = ref.watch(nozzleIdsProvider);
//     final expectedDispensingIds = ref.watch(dispensingUnitsProvider);
//     final Set<String> dispensingUnits = {};
//     // List<int> nozzleIds = [];
//  final nozzleIds = <int>{};

    
//     if (expectedNozzleIds.isEmpty) {
//       Utils.printLog("⚠️ No nozzle IDs found in expected list!");
//     } else {
//       Utils.printLog("📋 List of expected nozzle IDs:");
//       for (var id in expectedNozzleIds) {
//         Utils.printLog("   🔸 Nozzle ID: $id");
//       }
//     }
   
//     Utils.printLog(
//         "🔍 Validation Start: Found ${fuelSaleRequests.length} fuelSaleRequests");

//     for (var request in fuelSaleRequests) {
//       final unit = request.dispensingUnit;
//       final hasImage =
//           request.receiptCopy != null && request.receiptCopy!.isNotEmpty;
//       final hasDate = request.date != null && request.date!.isNotEmpty;
//       final hasTime = request.time != null && request.time!.isNotEmpty;
//       final readings = request.nozzleReadings;



//   if (unit != null && unit.isNotEmpty) {

//     Utils.printLog("unit :::::::::::::::::::::::::::::::::::: $unit");
//     dispensingUnits.add(unit);
//   }

//       Utils.printLog("📌 Validating unit: $unit");
//       Utils.printLog("   - Date: ${request.date}");
//       Utils.printLog("   - Time: ${request.time}");
//       Utils.printLog("   - HasImage: $hasImage");
//       Utils.printLog("   - Readings: ${readings?.length ?? 0}");

//       if (!hasImage) {
//         Utils.printLog(
//             "❌ Validation failed: Missing Receipt Image for unit $unit");
//         Utils.showToasts("Please upload receipt image for unit $unit", context,
//             ToastGravity.CENTER);
//         return false;
//       }

//       if (!hasDate) {
//         Utils.printLog("❌ Validation failed: Missing Date for unit $unit");
//         Utils.showToasts("Please select a date for unit $unit", context,
//             ToastGravity.CENTER);
//         return false;
//       }

//       if (!hasTime) {
//         Utils.printLog("❌ Validation failed: Missing Time for unit $unit");
//         Utils.showToasts("Please select a time for unit $unit", context,
//             ToastGravity.CENTER);
//         return false;
//       }

//       if (readings == null || readings.isEmpty) {
//         Utils.printLog(
//             "❌ Validation failed: No nozzle readings for unit $unit");
//         Utils.showToasts("Please enter nozzle readings for unit $unit", context,
//             ToastGravity.CENTER);
//         return false;
//       }

//       for (var reading in readings) {
//         if (reading.closingReading == null || reading.closingReading == 0.0) {
//           Utils.printLog(
//               "❌ Validation failed: Invalid closing reading for nozzle ${reading.nozzleId} in unit $unit");
//           Utils.showToasts(
//             "Please enter valid closing reading for nozzle ${reading.nozzleId} in unit $unit",
//             context,
//             ToastGravity.CENTER,
//           );
//           return false;
//         }
//          if (reading.nozzleId != null && !nozzleIds.contains(reading.nozzleId)) {
//       nozzleIds.add(reading.nozzleId!);
//     }

//       }


//        if(dispensingUnits.length==expectedDispensingIds.length &&   dispensingUnits.containsAll(expectedDispensingIds)){
//     if (nozzleIds.length == expectedNozzleIds.length &&
//               nozzleIds.containsAll(expectedNozzleIds)) {

//                 return true;
//             // The sets match
//           } else {
//              Utils.printLog("nozzleIds :::: $nozzleIds    expectedNozzleIds::: $expectedNozzleIds");
//             // They don't match, handle errorF
//             Utils.showToasts("Please fill all nozzle data", context, ToastGravity.CENTER);
//             return false;
          
//           }
//       }else{
//         Utils.printLog("dispensingUnits :::: $dispensingUnits    expectedDispensingIds::: $expectedDispensingIds");
//           Utils.showToasts("Please fill all dispensing data", context, ToastGravity.CENTER);
// return false;
//       }

     


    

          
//     }

//     if (fuelSaleRequests.isEmpty) {
//       Utils.printLog("❌ No fuel sale requests available");
//       Utils.showToasts(
//         "Please enter fuel sale details first.",
//         context,
//         ToastGravity.CENTER,
//       );
//       return false;
//     }

//     Utils.printLog(
//         "✅ Validation Success: All dispensing units have Date, Time, Image, and Readings");
//     return true;
//   }
Future<bool> _validateDispensingUnitData(BuildContext context) async {
  final provider = ref.read(salesCalculationProvider);
  final fuelSaleRequests = provider.fuelSaleRequests ?? [];

  final expectedNozzleIds = ref.watch(nozzleIdsProvider);
  final expectedDispensingIds = ref.watch(dispensingUnitsProvider);

  final Set<String> dispensingUnits = {};
  final Set<int> nozzleIds = {};

  Utils.printLog("🔍 Starting validation for ${fuelSaleRequests.length} fuelSaleRequests");
  Utils.printLog("🔍 expectedNozzleIds${expectedNozzleIds.length} ");

  if (fuelSaleRequests.isEmpty) {
    Utils.printLog("❌ No fuel sale requests available");
    Utils.showToasts(
      "Please enter fuel sale details first.",
      context,
      ToastGravity.CENTER,
    );
    return false;
  }

  if (expectedNozzleIds.isEmpty) {
    Utils.printLog("⚠️ No nozzle IDs found in expected list!");
  } else {
    Utils.printLog("📋 Expected nozzle IDs:");
    for (var id in expectedNozzleIds) {
      Utils.printLog("   🔸 Nozzle ID: $id");
    }
  }

  for (var request in fuelSaleRequests) {
    final unit = request.dispensingUnit;
    final hasImage = request.receiptCopy?.isNotEmpty ?? false;
    final hasDate = request.date?.isNotEmpty ?? false;
    final hasTime = request.time?.isNotEmpty ?? false;
    final readings = request.nozzleReadings;

    Utils.printLog("📌 Validating unit: $unit");
    Utils.printLog("   - Date: ${request.date}");
    Utils.printLog("   - Time: ${request.time}");
    Utils.printLog("   - HasImage: $hasImage");
    Utils.printLog("   - Readings: ${readings?.length ?? 0}");

    // ✅ Validate dispensing unit fields
    if (!hasImage) {
      Utils.printLog("❌ Missing receipt image for unit $unit");
      Utils.showToasts("Please upload receipt image for unit $unit", context, ToastGravity.CENTER);
      return false;
    }

    if (!hasDate) {
      Utils.printLog("❌ Missing date for unit $unit");
      Utils.showToasts("Please select a date for unit $unit", context, ToastGravity.CENTER);
      return false;
    }

    if (!hasTime) {
      Utils.printLog("❌ Missing time for unit $unit");
      Utils.showToasts("Please select a time for unit $unit", context, ToastGravity.CENTER);
      return false;
    }

    if (readings == null || readings.isEmpty) {
      Utils.printLog("❌ No nozzle readings for unit $unit");
      Utils.showToasts("Please enter nozzle readings for unit $unit", context, ToastGravity.CENTER);
      return false;
    }

    // ✅ Add valid dispensing unit
    if (unit != null && unit.isNotEmpty) {
      dispensingUnits.add(unit);
    }

    // ✅ Validate nozzle readings
    for (var reading in readings) {
      if (reading.closingReading == null || reading.closingReading == 0.0) {
        Utils.printLog("❌ Invalid closing reading for nozzle ${reading.nozzleId} in unit $unit");
        Utils.showToasts(
          "Please enter valid closing reading for nozzle ${reading.nozzleId} in unit $unit",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if (reading.nozzleId != null) {
        nozzleIds.add(reading.nozzleId!);
      }
    }
  }

  // ✅ Final validation after loop
  if (dispensingUnits.length != expectedDispensingIds.length ||
      !dispensingUnits.containsAll(expectedDispensingIds)) {
    Utils.printLog("❌ Dispensing unit mismatch");
    Utils.printLog("dispensingUnits :::: $dispensingUnits");
    Utils.printLog("expectedDispensingIds ::: $expectedDispensingIds");
    Utils.showToasts("Please fill all dispensing data", context, ToastGravity.CENTER);
    return false;
  }

  if (nozzleIds.length != expectedNozzleIds.length ||
      !nozzleIds.containsAll(expectedNozzleIds)) {
    Utils.printLog("❌ Nozzle ID mismatch");
    Utils.printLog("nozzleIds :::: $nozzleIds");
    Utils.printLog("expectedNozzleIds ::: $expectedNozzleIds");
    Utils.showToasts("Please fill all nozzle data", context, ToastGravity.CENTER);
    return false;
  }

  Utils.printLog("✅ All dispensing units and nozzle readings validated successfully.");
  return true;
}






  bool validatePaymentData(BuildContext context) {
    final payments = ref.read(salesCalculationProvider).salePaymentInputs ?? [];
    final upiPayments =
        ref.read(salesCalculationProvider).upiPaymentInputs ?? [];
    final itpsCarryForward = ref.watch(itpscarryForward);
    Utils.printLog(" payments  ::: ${payments}");

    if (payments.isEmpty && upiPayments.isEmpty) {
      Utils.showToasts(
        "Please add at least one Payment.",
        context,
        ToastGravity.CENTER,
      );
      return false;
    }

    // 🔍 Validate Sale Payments
    for (final p in payments) {
      Utils.printLog("payment : $p");
      final amount = p.amount ?? 0;
      final carryForward = p.carryForward ?? 0;
      final hasImage = p.paymentImage != null && p.paymentImage!.isNotEmpty;
      final paymentType = p.paymentType ?? "";
      Utils.printLog("carryForward : ${carryForward}");
      Utils.printLog("paymentType : ${paymentType}");
      if (amount <= 0 && carryForward <= 0) {
        continue;
      }

      final imageRequired =
          (carryForward > 0 || amount > 0) && paymentType != "Cash";
      if (imageRequired && !hasImage) {
        Utils.showToasts(
          "Please attach image for $paymentType.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if (amount <= 0 && carryForward == 0) {
        Utils.showToasts(
          "Enter valid amount for $paymentType.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if (paymentType == "Online Payment" &&
          (p.utrNo == null || p.utrNo!.trim().length < 5)) {
        Utils.showToasts(
          "Enter valid UTR for Online Payment.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }
    }

    for (final u in upiPayments) {
      final amount = u.amount ?? 0;
      final carryForward = u.carryForward ?? 0;
      final hasImage = u.paymentImage != null && u.paymentImage!.isNotEmpty;
      final paymentType = u.paymentType ?? "";

      if (amount <= 0 && carryForward <= 0) {
        continue;
      }

      if (paymentType.isEmpty) {
        Utils.showToasts(
          "Please select UPI type.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if ((amount > 0 || carryForward > 0) && paymentType == "ITPS") {
        Utils.showToasts(
          "Please attach image for $paymentType UPI payment.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if ((amount > 0 || carryForward > 0) && !hasImage) {
        Utils.showToasts(
          "Please attach image for $paymentType UPI payment.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if (amount <= 0 && carryForward == 0) {
        Utils.showToasts(
          "Enter valid UPI amount.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if (itpsCarryForward.isNotEmpty && !hasImage && paymentType != "Cash") {
        Utils.showToasts(
          "Please attach image for $paymentType.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }
    }

    return true;
  }
}
