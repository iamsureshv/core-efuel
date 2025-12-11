import 'package:efuelsoft/Screens/admin/compitator_analysis/add_compitator_analysis_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/delete_compitator_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/update_compitator_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CompetitorAnalysisScreen extends ConsumerStatefulWidget {
  const CompetitorAnalysisScreen({super.key});

  @override
  ConsumerState<CompetitorAnalysisScreen> createState() =>
      _CompetitorAnalysisScreenState();
}

class _CompetitorAnalysisScreenState
    extends ConsumerState<CompetitorAnalysisScreen> {
  String? selectedCompetitorRequestListRequest;

  String? selectedMonth = "All";
  String? selectedPrimary;
  String? selectedSecondary;

  int loginUserId = 0;
  int petrolPumpId = 0;

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    final competitorList =
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getprimaryCompitatorProvider);
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: "Competitor Analysis",
            backgroundColor: Constant.WHITE_SECONDARY,
            leading: IconButton(
              onPressed: () =>
                  NavUtil.navigateToPushScreen(context, const DrawerScreen()),
              icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  showSelectionBottomSheet(
                    context: context,
                    title: "Competitor Analysis",
                    items: ListUtil.competitorRequestList,
                    selectedValue: selectedCompetitorRequestListRequest,
                    selectedFilter: selectedCompetitorRequestListRequest != null
                        ? true
                        : false,
                    onItemSelected: (value) {
                      Utils.printLog("Selected Income Tax $value");

                      setState(() {
                        selectedCompetitorRequestListRequest = value;
                      });

                      Future.delayed(const Duration(milliseconds: 50), () {
                        if (selectedCompetitorRequestListRequest ==
                            "Add Competitor") {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Add Competitor",
                            child: const AddCompitatorAnalysisBottomSheet(
                              header: "Add Competitor",
                              isEdit: false,
                            ),
                          );
                        } else if (selectedCompetitorRequestListRequest ==
                            "Remove Competitor") {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Remove Competitor",
                            child: const DeleteCompetitorBottomSheet(
                              header: "Remove Competitor",
                              isEdit: false,
                            ),
                          );
                        } else {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Edit Competitor",
                            child: const UpdateCompetitorAnalysisBottomSheet(
                              header: "Edit Competitor",
                              isEdit: true,
                            ),
                          );
                        }
                      });
                    },
                  );
                },
                icon: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS),
              ),
            ],
          ),
          body: Container(
            color: Constant.WHITE_SECONDARY,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                competitorList.when(
                  data: (data) {
                    final list = data.competitorList ?? [];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: AppStyles.cardContainerDecoration(context),
                      child: Column(
                        children: [
                          _buildDropdownCard(
                            context,
                            title: "Primary Competitor",
                            items: list,
                            selectedValue: selectedPrimary,
                            onItemSelected: (val) =>
                                setState(() => selectedPrimary = val),
                          ),
                          const SizedBox(height: 10),
                          _buildDropdownCard(
                            context,
                            title: "Secondary Competitor",
                            items: list,
                            selectedValue: selectedSecondary,
                            onItemSelected: (val) =>
                                setState(() => selectedSecondary = val),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Center(child: ColorLoader3()),
                  error: (e, s) => Center(
                      child: Text(
                    "No competitor names available",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  )),
                ),
                const SizedBox(height: 10),
                Text(
                  'Performance',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24,
                  ),
                ),
                _buildMonthTabs(),
                const SizedBox(height: 10),
                Expanded(child: _buildPerformanceCards(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            title == "Primary Competitor"
                ? Constant.GREEN_PRIMARY
                : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        _buildSelectionField(
          context: context,
          title: title,
          items: items,
          selectedValue: selectedValue,
          selectedFilter: selectedValue != null,
          onItemSelected: onItemSelected,
        ),
      ],
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return GestureDetector(
      onTap: () => showSelectionBottomSheet(
        context: context,
        title: title,
        items: items,
        selectedFilter: selectedFilter,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
      ),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: title == "Primary Competitor"
                  ? Constant.GREEN_PRIMARY
                  : Constant.BLACK_SECONDARY),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? title,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.customTextStyle(
                  context,
                  title == "Primary Competitor"
                      ? Constant.GREEN_PRIMARY
                      : Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            SizedBox(
              height: Constant.SIZE_10,
              width: Constant.SIZE_10,
              child: SvgPicture.asset(
                ImageAndSvgUtils.ARROW_DOWN_SVG,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthTabs() {
    final months = ListUtil.monthList;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_50,
            child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: months.length + 1,
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                bool isAllSelected = index == 0 && selectedMonth == "All";
                bool isSelected =
                    index > 0 && selectedMonth == months[index - 1];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMonth = index == 0 ? "All" : months[index - 1];
                    });
                  },
                  child: Container(
                    height: Constant.CONTAINER_SIZE_40,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isAllSelected || isSelected
                              ? Constant.GREEN_PRIMARY
                              : Constant.transparent,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        index == 0 ? "All" : months[index - 1],
                        style: AppStyles.customTextStyle(
                          context,
                          (isAllSelected || isSelected)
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
          ),
        ),
      ],
    );
  }

  List<CompetitorPerformanceList> _fullList = [];
  List<CompetitorPerformanceList> _filteredList = [];

  Widget _buildPerformanceCards(BuildContext context) {
    if (selectedPrimary == null ||
        selectedSecondary == null ||
        !_isInitialized) {
      return Center(
        child: Text(
          "Please select primary and secondary competitor first",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_20,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'primaryCompetitorName': selectedPrimary,
      'secondaryCompetitorName': selectedSecondary,
      'partUrl': NetworkUrl.getCompitatorPerformanceUrl,
    });

    final performanceProvider =
        ref.watch(getCompitatorPerformaceProvider(params));

    return performanceProvider.when(
      data: (data) {
        _fullList = data.competitorPerformanceList ?? [];

        // Apply month filter locally
        _filteredList = selectedMonth == "All"
            ? _fullList
            : _fullList.where((e) => e.month == "$selectedMonth-2025").toList();

        if (_filteredList.isEmpty) {
          return Center(
              child: Text(
            "No performance data available",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_20,
            ),
          ));
        }

        return GridView.builder(
          itemCount: _filteredList.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: (Platform.isIOS) ? 1.2 : 1.4,
          ),
          itemBuilder: (context, index) {
            final item = _filteredList[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    item.fuelType ?? "-",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.opacity,
                          color: Constant.GREEN_PRIMARY, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        item.totalPurchaseVolumeOfCompetitorOne?.toString() ??
                            "-",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                  const DividerWidget(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.opacity, color: Colors.grey, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        item.totalPurchaseVolumeOfCompetitorTwo?.toString() ??
                            "-",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: ColorLoader3()),
      error: (e, s) => Center(
        child: Text(
          "Error loading performance",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
    );
  }
}
