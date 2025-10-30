import 'package:efuelsoft/Screens/admin/sales/daily_sales_register/daily_sales_register_list.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/sale_calculation_list_tab.dart';
import 'package:efuelsoft/common/app_imports.dart';

enum StockTab { currentStock, stockVariation }

class SalesListTabScreen extends ConsumerStatefulWidget {
  const SalesListTabScreen({super.key, this.selectedStock});

  final StockTab? selectedStock;

  @override
  ConsumerState<SalesListTabScreen> createState() => _SalesListTabScreenState();
}

class _SalesListTabScreenState extends ConsumerState<SalesListTabScreen> {
  StockTab selectedTab = StockTab.currentStock;
  @override
  void initState() {
    super.initState();
    if (widget.selectedStock != null) {
      selectedTab = widget.selectedStock ?? StockTab.currentStock;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () =>
              NavUtil.navigateToPushScreen(context, const DashboardScreen()),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_24)),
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
                margin: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16),
                decoration: BoxDecoration(
                  color: Constant.TAB_COLOR,
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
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
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_25),
                            ),
                          ),
                          child: Text(
                            'Sales Calculation',
                            style: AppStyles.customTextStyle(
                              context,
                              selectedTab == StockTab.currentStock
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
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
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == StockTab.stockVariation
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_25),
                          ),
                        ),
                        child: Text(
                          'Daily Sales Register',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == StockTab.stockVariation
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: Constant.SIZE_10),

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
    );
  }
}
