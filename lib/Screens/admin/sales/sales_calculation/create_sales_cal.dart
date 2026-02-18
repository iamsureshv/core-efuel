import 'package:efuelsoft/Screens/admin/sales/sales_calculation/closing_volume_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_sale_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';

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
  bool get wantKeepAlive => true;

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

    if (widget.isEdit == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.invalidate(salesCalculationCacheProvider);
      });
    }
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
    final ediProvider = ref.read(salesCalculationCacheProvider);
    Utils.printLog(
        "  ediProvider :          ${ediProvider.closingResponses.toString()}");
    return WillPopScope(
      onWillPop: () async {
        if (_mainTabController.index > 0) {
          _mainTabController.animateTo(_mainTabController.index - 1);
          return false;
        }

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

        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: CustomAppBar(
          title: widget.isEdit
              ? "Edit Sales Calculation"
              : "Create Sales Calculation",
          leading: IconButton(
            onPressed: () {
              if (_mainTabController.index > 0) {
                _mainTabController.animateTo(_mainTabController.index - 1);
              } else {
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
              }
            },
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
                          String formattedDate = "";
                          try {
                            Utils.printLog(
                                " widget.saleDate   :: ${widget.saleDate}");
                            DateTime parsedDate =
                                DateTime.parse(widget.saleDate ?? "");
                            formattedDate = DateFormat("dd-MM-yyyy HH:mm")
                                .format(parsedDate);
                          } catch (e) {
                            Utils.printLog(
                                "❌ Error parsing sale['date']: ${widget.saleDate}, error: $e");
                            formattedDate = ""; // fallback
                          }

                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Add Non-fuel Sale",
                            child: CreateNonFuelSaleBottomSheet(
                              header: "Add Non-fuel Sale",
                              isEdit: false,
                              saleDate: widget.saleDate,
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
                child: IndexedStack(
                  index: _mainTabController.index,
                  children: [
                    CreateFuelsaleData(
                      saleDate: widget.saleDate,
                      isEdit: widget.isEdit,
                      openingBalance: widget.openingBalance,
                    ),
                    CreateNonFuelDetails(
                      saleDate: widget.saleDate,
                      screenName: "Create",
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
                  // Check if we have data before showing closing volume sheet
                  final cacheClosure = ref.read(salesCalculationCacheProvider);
                  final hasCacheData = cacheClosure.closingResponses.isNotEmpty;
                  final isDataLoaded = ref.watch(dataLoaded);

                  /// ✅ In edit mode: require both dataLoaded AND cache data
                  /// In create mode: always allow (network fetch inside sheet)
                  final canProceed = widget.isEdit 
                      ? (isDataLoaded && hasCacheData)
                      : true;
Utils.printLog("canProceed to Closing Volume: ${cacheClosure}");
                  if (!canProceed) {
                    Utils.showToasts(
                      "Closing volume data not available. Please try again.",
                      context,
                      ToastGravity.CENTER,
                    );
                    return;
                  }

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "Closing Volume",
                    child: ClosingVolumeBottomSheet(
                      header: "Closing Volume",
                      isEdit: widget.isEdit,
                      saleId: widget.saleId,
                      saleDate: widget.saleDate,
                      openingBalance: widget.openingBalance,
                    ),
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

  List<FuelSaleResponses> convertRequestsToResponses(
    List<FuelSaleRequests> fuelSaleRequests,
  ) {
    Utils.printLog(
        "Converting ${fuelSaleRequests} FuelSaleRequests to FuelSaleResponses");
    final List<FuelSaleResponses> responses = [];

    for (final req in fuelSaleRequests) {
      if (req.nozzleReadings == null || req.nozzleReadings!.isEmpty) continue;

      for (final nozzle in req.nozzleReadings!) {
        Utils.printLog(
            "Processing Nozzle - ID: ${nozzle.nozzleId}, Fuel Type: ${nozzle.fuelType}, Sale Volume: ${nozzle.saleVolume}, Sale Amount: ${nozzle.saleAmount}");
        final fuelType =
            (nozzle.fuelType != null && nozzle.fuelType!.trim().isNotEmpty)
                ? nozzle.fuelType!
                : "Fuel";

        final qty = nozzle.saleVolume ?? 0.0;
        final amount = nozzle.saleAmount ?? 0.0;

        responses.add(FuelSaleResponses(
          fuelType: fuelType,
          quantity: qty,
          salesAmount: amount,
        ));

        Utils.printLog(
            "Adding nozzle - Fuel Type: $fuelType, Qty: $qty, Amount: $amount");
      }
    }

    return responses;
  }

  Future<bool> _validateDispensingUnitData(BuildContext context) async {
    Utils.printLog("🔹 Entered _validateDispensingUnitData");

    final provider = ref.read(salesCalculationProvider);
    final editProvider = ref.read(salesCalculationCacheProvider);

    // Determine which data to use
    final bool isEdit = widget.isEdit ?? false;
    final List<FuelSaleRequests> fuelSaleRequests = [];

    if (isEdit) {
      // ✅ Edit mode → only use edit cache
      Utils.printLog("🔹 Using only edit cache data for validation.");
      for (var unit in editProvider.unitResponses) {
        final unitKey = unit.dispensingUnit;
        if (unitKey == null || unitKey.isEmpty) continue;

        fuelSaleRequests.add(FuelSaleRequests(
          dispensingUnit: unitKey,
          receiptCopy: unit.receiptCopy,
          date: unit.date,
          time: unit.time,
          nozzleReadings: (unit.dispensingUnitSales ?? []).map((nozzle) {
            return NozzleReadings(
              id: nozzle.nozzleId,
              nozzleId: nozzle.nozzleId,
              nozzleNumber: nozzle.nozzleNumber,
              fuelType: nozzle.fuelType ?? "",
              openingReading: nozzle.openingNozzleReading ?? 0.0,
              closingReading: nozzle.closingNozzleReading ?? 0.0,
              saleVolume: nozzle.salesVolume ?? 0.0,
              saleAmount: nozzle.salesAmount ?? 0.0,
            );
          }).toList(),
        ));
      }
    } else {
      // ✅ Normal/new mode → use provider data
      Utils.printLog("🔹 Using provider data for validation.");
      if (provider.fuelSaleRequests?.isNotEmpty == true) {
        fuelSaleRequests.addAll(provider.fuelSaleRequests!);
      }
    }

    if (fuelSaleRequests.isEmpty) {
      Utils.showToasts(
        "Please enter fuel sale details first.",
        context,
        ToastGravity.CENTER,
      );
      return false;
    }

    // ---------------- COLLECT FUEL TYPES ----------------
    final Set<String> fuelTypes = {};
    final Set<String> editFuelTypes = {};

    for (var request in fuelSaleRequests) {
      for (var nozzle in request.nozzleReadings ?? []) {
        if (nozzle.fuelType.isNotEmpty) fuelTypes.add(nozzle.fuelType);
      }
    }

    for (var unit in editProvider.unitResponses) {
      if (unit.fuelType != null && unit.fuelType!.isNotEmpty)
        editFuelTypes.add(unit.fuelType!);
      for (var nozzle in unit.dispensingUnitSales ?? []) {
        if (nozzle.fuelType != null && nozzle.fuelType!.isNotEmpty)
          editFuelTypes.add(nozzle.fuelType!);
      }
    }

    Utils.printLog("✅ All Fuel Types Present: ${fuelTypes.join(', ')}");
    Utils.printLog(
        "✅ All Edit Fuel Types Present: ${editFuelTypes.join(', ')}");

    // ---------------- VALIDATION ----------------
    final isEditFuelSale = ref.read(editfuelsaleCal);
    final expectedNozzleIds = ref.watch(nozzleIdsProvider);
    final expectedDispensingIds = ref.watch(dispensingUnitsProvider);

    final Set<String> dispensingUnits = {};
    final Set<int> nozzleIds = {};
    bool xgFound = false;

    for (var request in fuelSaleRequests) {
      final unit = request.dispensingUnit;
      final hasImage = request.receiptCopy?.isNotEmpty ?? false;
      final hasDate = request.date?.isNotEmpty ?? false;
      final hasTime = request.time?.isNotEmpty ?? false;

      final readings = request.nozzleReadings ?? [];

      if (!hasImage && !isEditFuelSale) {
        Utils.showToasts("Please upload receipt image for unit $unit", context,
            ToastGravity.CENTER);
        return false;
      }

      if (!hasDate) {
        Utils.showToasts("Please select a date for unit $unit", context,
            ToastGravity.CENTER);
        return false;
      }

      if (!hasTime) {
        Utils.showToasts("Please select a time for unit $unit", context,
            ToastGravity.CENTER);
        return false;
      }

      if (readings.isEmpty) {
        Utils.showToasts("Please enter nozzle readings for unit $unit", context,
            ToastGravity.CENTER);
        return false;
      }

      if (unit != null && unit.isNotEmpty) dispensingUnits.add(unit);

      for (var reading in readings) {
        if (reading.fuelType == "XG") xgFound = true;

        if (reading.closingReading == 0.0) {
          Utils.showToasts(
              "Please enter valid closing reading for nozzle ${reading.nozzleId} in unit $unit",
              context,
              ToastGravity.CENTER);
          return false;
        }

        if (reading.nozzleId != null) nozzleIds.add(reading.nozzleId!);
      }
    }

    if (!xgFound && editFuelTypes.contains("XG")) {
      Utils.printLog("⚠️ XG fuel type is present in edit cache.");
    }

    if (dispensingUnits.length != expectedDispensingIds.length ||
        !dispensingUnits.containsAll(expectedDispensingIds)) {
      Utils.showToasts(
          "Please fill all dispensing unit data", context, ToastGravity.CENTER);
      return false;
    }

    if (nozzleIds.length != expectedNozzleIds.length ||
        !nozzleIds.containsAll(expectedNozzleIds)) {
      Utils.showToasts(
          "Please fill all nozzle data", context, ToastGravity.CENTER);
      return false;
    }

    // ---------------- SAVE FINAL RESPONSES ----------------
    final convertedList = convertRequestsToResponses(fuelSaleRequests);
    ref.read(fuelSaleResponsesProvider.notifier).state = convertedList;

    Utils.printLog(
        "✅ All dispensing units and nozzle readings validated successfully.");
    Utils.printLog("🔹 Fuel Sale Responses Saved: $convertedList");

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
      Utils.printLog("hasImage : ${hasImage}");
      if (amount <= 0 && carryForward <= 0) {
        continue;
      }

      final imageRequired = (carryForward > 0 || amount > 0) &&
          paymentType != "Cash Hand Over To The Owner";
      if (imageRequired && !hasImage && paymentType != "UPI Payments") {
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
      Utils.printLog("paymentType : ${paymentType}");
      Utils.printLog("hasImage : ${hasImage}");
      Utils.printLog(
          "carryForward : ${carryForward} and amount : ${amount}   images  ::: ${u.paymentImage}");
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

      if ((amount > 0 || carryForward > 0) &&
          paymentType == "ITPS" &&
          paymentType != "UPI Payments") {
        Utils.showToasts(
          "Please attach image for $paymentType UPI payment.",
          context,
          ToastGravity.CENTER,
        );
        return false;
      }

      if ((amount > 0 || carryForward > 0) &&
          !hasImage &&
          paymentType != "UPI Payments") {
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

      if (itpsCarryForward.isNotEmpty &&
          !hasImage &&
          paymentType != "Cash Hand Over To The Owner") {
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
