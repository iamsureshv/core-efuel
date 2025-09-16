import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_provider.dart';

enum StockTab { currentStock, stockVariation }

class StockLevelsScreen extends ConsumerStatefulWidget {
  const StockLevelsScreen({super.key});

  @override
  ConsumerState<StockLevelsScreen> createState() => _StockLevelsScreenState();
}

class _StockLevelsScreenState extends ConsumerState<StockLevelsScreen> {
  StockTab selectedTab = StockTab.currentStock;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Stock Levels",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          if (selectedTab == StockTab.stockVariation)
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
                      const DateRangeBottomSheet(screenFrom: "stockVeriation"),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTabSelector(),
            SizedBox(height: Constant.SIZE_08,),
            Expanded(
              child: selectedTab == StockTab.currentStock
                  ? const CurrentStockLevelsScreen()
                  : const StockVariationScreen(),
            ),
          ],
        ),
      ),
      floatingActionButton: selectedTab == StockTab.currentStock
          ? FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
              ),
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () => _showAddStockBottomSheet(context),
              child: const Icon(Icons.add, size: 30),
            )
          : null,
    );
  }

  Widget _buildTabSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Constant.TAB_COLOR,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: StockTab.values.map((tab) {
          final isSelected = tab == selectedTab;
          final label = tab == StockTab.currentStock
              ? 'Current stock'
              : 'Stock Variation';

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: TextButton(
                onPressed: () => setState(() => selectedTab = tab),
                style: TextButton.styleFrom(
                  backgroundColor:
                      isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Text(
                  label,
                  style: AppStyles.customTextStyle(
                    context,
                    isSelected
                        ? Constant.WHITE_PRIMARY
                        : Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showAddStockBottomSheet(BuildContext context) {
    ref.invalidate(fuelAndNonFuelStockProvider);
    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: const AddStockLevelBottomSheet(
        selectedLeaveType: '',
        isEdit: false,
      ),
    );
  }
}
