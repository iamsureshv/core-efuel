import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/common/app_imports.dart';

class SaleCalculationPreview extends ConsumerStatefulWidget {
  const SaleCalculationPreview(
      {super.key,
      required this.isEdit,
      required this.saleDate,
      required this.openingBalance,
      this.saleId});

  final bool isEdit;
  final String? saleId;
  final String? saleDate;

  final String openingBalance;

  @override
  SalesCalculationPageState createState() => SalesCalculationPageState();
}

class SalesCalculationPageState extends ConsumerState<SaleCalculationPreview>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  int currentTabIndex = 0;
  String totalAmount = "";

  late TabController _mainTabController;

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
    _calculateTotalAmount();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    super.dispose();
  }

  void _calculateTotalAmount() {
    // final computedTotal = ref.read(totalSaleAmountProvider);
    // final totalPayment = ref.read(totalPaymentAmountProvider);

    // final balanceAmount = computedTotal - totalPayment;

    // Set value in state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final openingBalance = ref.watch(openingBalanceProvider);
      final fuelSales = ref.watch(fuelSaleResponsesProvider);
      final totalGiven = ref.watch(totalCreditGivenProvider);
      final totalReceived = ref.watch(totalCreditReceivedProvider);
      final totalAdvance = ref.watch(totalAdvanceSalaryProvider);
      final nonfuelSaleDetails = ref.watch(nonFuelSaleDataProvider);

      Text("Credit Given: $totalGiven");
      Text("Credit Received: $totalReceived");
      Text("Advance Salary: $totalAdvance");
      Utils.printLog("openingBalance :: $openingBalance");
      final totalDgFuel = ref.watch(totalDgFuelAmountProvider);
      final otherexpense = ref.watch(totalExpenseAmountProvider);
      final advanceSalaryExpense = ref.watch(totalAdvanceSalaryExpenseProvider);

      final totalPayment = ref.watch(totalPaymentAmountProvider);
      final carryForward = ref.watch(totalCarryForwardAmountProvider);
      final grandaTotalPayment = totalPayment + carryForward;

      final GrandtotalExpanse =
          totalDgFuel + otherexpense + advanceSalaryExpense;

      final totalfuelSales = fuelSales.fold<double>(
        0.0,
        (prev, fuel) => prev + (fuel.salesAmount ?? 0.0),
      );
      final totalNonFuelSales = nonfuelSaleDetails?.nonFuelSales
              ?.expand((category) => category.productType ?? [])
              .expand((productType) => productType.product ?? [])
              .fold<double>(
                  0.0, (sum, product) => sum + (product.total ?? 0.0)) ??
          0.0;
      double openingBalances = double.tryParse(widget.openingBalance) ?? 0.0;
      final totalSale = (totalfuelSales +
              totalNonFuelSales +
              totalReceived +
              openingBalances) -
          (totalGiven + GrandtotalExpanse);
      setState(() {
        totalAmount = (totalSale - grandaTotalPayment).toStringAsFixed(2);
      });

      Utils.printLog("Opening balanc ${widget.openingBalance}");
      ref
          .read(salesCalculationProvider.notifier)
          .setOpeningBalance(double.tryParse(widget.openingBalance) ?? 0.0);

      ref
          .read(salesCalculationProvider.notifier)
          .setTotalAmount(double.parse(totalAmount));
    });
  }

  void _scrollToSelectedTab() {
    final selectedTabIndex = _mainTabController.index;
    final double offset = selectedTabIndex * 120.0;
    _scrollController.animateTo(offset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Preview",
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Column(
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
                          width: Constant.SIZE_10,
                        ),
                        Text(
                          widget.openingBalance,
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
            height: Constant.SIZE_10,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(mainTabs.length, (index) {
                  final isSelected = _mainTabController.index == index;

                  return GestureDetector(
                    onTap: () {
                      _mainTabController.animateTo(index);
                      setState(() {});
                      _scrollToSelectedTab();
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
          const SizedBox(height: 10),
          Expanded(
            child: TabBarView(
              controller: _mainTabController,
              children: [
                const PreviewFuelsaleData(),
                CreateNonFuelDetails(
                  saleDate: widget.saleDate,
                  screenName: "Preview",
                ),
                CreditDetailsTab(saleDate: widget.saleDate),
                FuelAndExpenseScreen(saleDate: widget.saleDate),
                const PreviewSalesPaymentScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        height: Constant.CONTAINER_SIZE_50,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Total \nAmount",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(5.0),
                      child: Text(":"),
                    ),
                    SvgPicture.asset(
                      "assets/svgs/rupee.svg",
                      height: Constant.CONTAINER_SIZE_18,
                      width: Constant.CONTAINER_SIZE_18,
                      color: (double.tryParse(totalAmount) ?? 0) < 0
                          ? Constant.RED_PRIMARY
                          : Constant.GREEN_PRIMARY,
                    ),
                    Expanded(
                      child: Text(
                        totalAmount,
                        style: AppStyles.customTextStyle(
                            context,
                            (double.tryParse(totalAmount) ?? 0) < 0
                                ? Constant.RED_PRIMARY
                                : Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_24),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "Summary Report",
                    child: SummaryReportBottomSheet(
                        header: "Summary Report",
                        isEdit: widget.isEdit,
                        openingBalance: widget.openingBalance,
                        saleId: widget.saleId),
                  );
                },
                style: _buttonStyle(),
                child: Text(
                  StringsUtil.SUBMIT_TEXT,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Constant.GREEN_PRIMARY,
      foregroundColor: Constant.WHITE_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
    );
  }
}
