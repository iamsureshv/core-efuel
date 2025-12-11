import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/add_fuel_sale_data.dart';

class NonFuelSaleList extends ConsumerStatefulWidget {
  const NonFuelSaleList({super.key});

  @override
  NonFuelSaleListState createState() => NonFuelSaleListState();
}

class NonFuelSaleListState extends ConsumerState<NonFuelSaleList> {
  int loginUserId = 0;
  bool _isInitialized = false;
  String selectedMonth = "All";

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() {
      loginUserId = userId ?? 0;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) return const Center(child: ColorLoader3());

    final params = jsonEncode({
      'id': loginUserId,
      'partUrl': "efuel/nonfuelsale/dates",
    });

    final asyncValue = ref.watch(getNonFuelSaleListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToWithReplacement(
            context, const CustomerAttendentDashboardScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getNonFuelSaleListProvider);
        },
        child: Scaffold(
          appBar: _buildAppBar(),
          body: Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                _buildMonthSelector(),
                Expanded(child: _buildSaleListBody(asyncValue)),
              ],
            ),
          ),
          floatingActionButton: _buildFAB(),
        ),
      ),
    );
  }

  /// AppBar
  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () {
          NavUtil.navigateToWithReplacement(
              context, const CustomerAttendentDashboardScreen());
        },
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: "Non-fuel Sale",
      backgroundColor: Constant.WHITE_SECONDARY,
    );
  }

  /// Month Filter Tabs
  Widget _buildMonthSelector() {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: ListUtil.monthList.length + 1,
        itemBuilder: (context, index) {
          final monthText = index == 0 ? "All" : ListUtil.monthList[index - 1];
          final isSelected = selectedMonth == monthText;

          return GestureDetector(
            onTap: () => setState(() => selectedMonth = monthText),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? Constant.GREEN_PRIMARY
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  monthText,
                  style: AppStyles.customTextStyle(
                    context,
                    isSelected
                        ? Constant.GREEN_PRIMARY
                        : Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Body Section with Async Sale Data
  Widget _buildSaleListBody(AsyncValue<NonFuleSaleListModel> asyncValue) {
    return asyncValue.when(
      data: (data) => _buildSaleList(data),
      loading: () => const Center(child: ColorLoader3()),
      error: (err, _) => Center(
        child: Text(
          err.toString(),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  /// Build List of Sale Items
  Widget _buildSaleList(NonFuleSaleListModel data) {
    final fullList = _buildFullMap(data);
    final filtered = _filterBySelectedMonth(fullList);

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          "No Data Found",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      itemCount: filtered.keys.length,
      itemBuilder: (context, monthIndex) {
        final month = filtered.keys.elementAt(monthIndex);
        final sales = filtered[month] ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(month),
            ...sales.map((sale) => _buildSaleTile(sale['date'] ?? "")).toList(),
          ],
        );
      },
    );
  }

  /// Build a full map from response
  Map<String, List<Map<String, String>>> _buildFullMap(
      NonFuleSaleListModel data) {
    final Map<String, List<Map<String, String>>> result = {};

    final months = data.months ?? [];
    for (final monthObj in months) {
      final monthKey = monthObj.month ?? '';
      final dateList = monthObj.dateList ?? [];

      final sortedDates = [...dateList];
      sortedDates.sort((a, b) {
        final dateA = DateFormat("dd-MM-yyyy").parse(a.date!);
        final dateB = DateFormat("dd-MM-yyyy").parse(b.date!);
        return dateB.compareTo(dateA); // ✅ latest first
      });

      if (monthKey.isNotEmpty && sortedDates.isNotEmpty) {
        result[monthKey] =
            sortedDates.map((e) => {'date': e.date ?? ''}).toList();
      }
    }

    return result;
  }

  /// Filter by selected month
  Map<String, List<Map<String, String>>> _filterBySelectedMonth(
      Map<String, List<Map<String, String>>> fullList) {
    if (selectedMonth == "All") return fullList;

    final formattedKey = "$selectedMonth-2025";
    return fullList.containsKey(formattedKey)
        ? {formattedKey: fullList[formattedKey]!}
        : {};
  }

  /// Month Heading
  Widget _buildMonthHeader(String month) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
      child: Text(
        month,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  /// Sale Card
  Widget _buildSaleTile(String date) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: Constant.SIZE_04, horizontal: Constant.SIZE_08),
      child: GestureDetector(
        onTap: () {
          ref.invalidate(getNonFuelSaleProvider);
          NavUtil.navigateToPushScreen(context, SalesDetailsScreen(date: date));
        },
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context),
          child: ListTile(
            title: Text(
              Utils.toSlashDateFormat(date),
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ),
        ),
      ),
    );
  }

  /// Floating Button
  Widget _buildFAB() {
    return FloatingActionButton(
      backgroundColor: Constant.GREEN_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
      ),
      foregroundColor: Constant.WHITE_PRIMARY,
      onPressed: () {
        NavUtil.navigateToPushScreen(
            context, const NonFuelSaleScreen(isEdit: false));
      },
      child: Icon(
        Icons.add,
        size: Constant.CONTAINER_SIZE_24,
        weight: Constant.CONTAINER_SIZE_16,
        opticalSize: Constant.CONTAINER_SIZE_30,
      ),
    );
  }
}
