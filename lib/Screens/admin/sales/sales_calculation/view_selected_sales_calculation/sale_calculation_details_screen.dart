import 'package:efuelsoft/common/app_imports.dart';

class SalesCalculationPage extends StatefulWidget {
  const SalesCalculationPage(
      {super.key,
      required this.saleDate,
      required this.status,
      required this.managerName,
      required this.openingBalance});
  final String saleDate;
  final String status;
  final String managerName;
  final String openingBalance;

  @override
  State<SalesCalculationPage> createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState extends State<SalesCalculationPage>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  final ScrollController _scrollController = ScrollController();
  int currentTabIndex = 0;
  final List<String> mainTabs = [
    "Fuel Sales",
    "Non-fuel Sales",
    "Credit",
    "Expense",
    "Payment",
    "Summary Report"
  ];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _mainTabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    super.dispose();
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
        title: "Sales Calculation Details",
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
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
                      setState(() {}); // Forces UI update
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
          const SizedBox(height: 10),
          Expanded(
            child: TabBarView(
              controller: _mainTabController,
              children: [
                FuelSalescalculationDetails(saleDate: widget.saleDate),
                const CreateNonFuelDetails(),
                const CreditDetailsTab(),
                const FuelAndExpenseScreen(),
                const PaymentDetailsScreen(),
                const SalesSummaryReporttab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: Constant.CONTAINER_SIZE_50,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Closing Balance",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
              const Text(":"),
              SvgPicture.asset(
                "assets/svgs/rupee.svg",
                height: 18,
                width: 18,
                color: Constant.GREEN_PRIMARY,
              ),
              Text(
                " 34,500",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.saleDate,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24)),
            Text(widget.managerName,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18)),
          ]),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Opening Balance',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14)),
              SizedBox(
                height: Constant.SIZE_06,
              ),
              Text(
                widget.openingBalance,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
