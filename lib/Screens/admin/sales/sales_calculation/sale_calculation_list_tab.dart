import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/closing_volume_provider.dart';

class CurrentStockTab extends ConsumerStatefulWidget {
  const CurrentStockTab({super.key});

  @override
  ConsumerState<CurrentStockTab> createState() => _CurrentStockTabState();
}

class _CurrentStockTabState extends ConsumerState<CurrentStockTab> {
  String? selectedStatus;
  int? petrolPumpId;
  bool _isInitialized = false;
  final List<String> creditStatusList = ["Pending", "Approved", "Rejected"];

  @override
  void initState() {
    super.initState();
    _loadPumpId();
  }

  Future<void> _loadPumpId() async {
    final id =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = id;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final apiParams = jsonEncode({
      'partUrl':
          'efuel/salesCalculation/last-six-months?petrolPumpId=$petrolPumpId',
    });

    final nonFuelSaleData = ref.watch(getDensityListProvider(apiParams));

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getDensityListProvider);
      },
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
            child: Row(
              children: [
                Expanded(child: _buildMonthSelector(context, selectedMonth)),
                SizedBox(width: Constant.SIZE_10),
                Expanded(child: _buildStatusSelector(context)),
              ],
            ),
          ),
          Expanded(
            child: nonFuelSaleData.when(
              data: (data) => _buildSaleList(context, data, selectedMonth),
              loading: () => Center(child: ColorLoader3()),
              error: (_, __) => _buildErrorWidget(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector(BuildContext context, String? selectedMonth) {
    final isSelectAllOrEmpty = selectedMonth == null || selectedMonth == "All";

    return _SelectionField(
      title: isSelectAllOrEmpty ? "Select Month" : selectedMonth,
      items: ListUtil.monthList,
      selectedValue: isSelectAllOrEmpty ? null : selectedMonth,
      selectedFilter: !isSelectAllOrEmpty,
      onItemSelected: (val) {
        ref.read(selectedMonthProvider.notifier).state = val ?? "All";
        setState(() => selectedMonth = val);
      },
    );
  }

  Widget _buildStatusSelector(BuildContext context) {
    return _SelectionField(
      title: "Select Status",
      items: creditStatusList,
      selectedValue: selectedStatus,
      selectedFilter: selectedStatus != null,
      onItemSelected: (val) {
        ref.read(selectedStatusProvider.notifier).state = val ?? '';
        setState(() => selectedStatus = val);
      },
    );
  }

  Widget _buildSaleList(
    BuildContext context,
    DensityList data,
    String? selectedMonth,
  ) {
    final fullList = <String, List<Map<String, dynamic>>>{};

    data.dataByMonth.forEach((month, entries) {
      fullList[month] = entries.map((entry) {
        return {
          "id": entry.salesCalculationId?.toString() ?? "",
          "date": entry.date ?? "",
          "user": entry.user ?? "N/A",
          "openingBalance": entry.openingBalance?.toString() ?? "0.0",
          "status": entry.status ?? "Not Submitted",
          "closingBalance": entry.closingBalance?.toString() ?? "0.0",
          "rejectedRemark": entry.rejectedRemark ?? "",
        };
      }).toList();
    });

    final filteredData =
        _filterSalesData(fullList, selectedMonth, selectedStatus);

    if (filteredData.isEmpty) {
      return Center(
        child: Text(
          "No Data Found",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_18),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: Constant.SIZE_05,
        vertical: Constant.SIZE_08,
      ),
      itemCount: filteredData.length,
      itemBuilder: (context, index) {
        final month = filteredData.keys.elementAt(index);
        final sales = filteredData[month]!;
        return _buildMonthlySection(context, month, sales);
      },
    );
  }

  Map<String, List<Map<String, dynamic>>> _filterSalesData(
    Map<String, List<Map<String, dynamic>>> fullList,
    String? selectedMonth,
    String? selectedStatus,
  ) {
    final result = <String, List<Map<String, dynamic>>>{};

    fullList.forEach((month, salesList) {
      final isMonthMatch = selectedMonth == "All" ||
          month.toLowerCase() == "${selectedMonth?.toLowerCase()} 2025";
      if (!isMonthMatch) return;

      final filtered = salesList.where((sale) {
        return selectedStatus == null ||
            selectedStatus.isEmpty ||
            sale["status"] == selectedStatus;
      }).toList();

      if (filtered.isNotEmpty) {
        result[month] = filtered;
      }
    });

    return result;
  }

  Widget _buildMonthlySection(
    BuildContext context,
    String month,
    List<Map<String, dynamic>> sales,
  ) {
    final formattedMonth = month
        .split(" ")
        .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase())
        .join(" ");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: Constant.SIZE_08,
            vertical: Constant.SIZE_05,
          ),
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
          decoration: AppStyles.listCardHeaderContainerDecoration(context),
          child: Text(
            formattedMonth,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
        ...sales.map((sale) => _buildSaleItem(context, sale)).toList(),
      ],
    );
  }

  Widget _buildSaleItem(BuildContext context, Map<String, dynamic> sale) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: Constant.SIZE_04, horizontal: Constant.SIZE_08),
      child: GestureDetector(
        onTap: () => _navigateToSaleScreen(context, sale),
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ListTile(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale["date"] ?? "",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    sale["user"] ?? "N/A",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (sale["status"] != null &&
                      (sale["status"] as String).isNotEmpty)
                    Text(
                      sale["status"] ?? "",
                      style: AppStyles.customTextStyle(
                        context,
                        _getStatusColor(sale["status"]),
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  SizedBox(width: Constant.SIZE_05),
                  SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToSaleScreen(BuildContext context, Map<String, dynamic> sale) {
    ref.invalidate(getNonFuelSaleProvider);
    ref.invalidate(salesCalculationProvider);
    ref.invalidate(closingVolumeProvider);

    ref.read(editnonfuelsaleCal.notifier).state = false;
    Utils.printLog("sale['closingBalance']: ${sale['closingBalance']}");
    final isNotSubmitted = sale['status'] == "Not Submitted";
    final screen = isNotSubmitted
        ? CreateSalesCalculationPage(
            isEdit: false,
            openingBalance: sale['openingBalance'] ?? "0.0",
            saleDate: sale['date'] ?? "",
          )
        : SalesCalculationPage(
            id: sale['id'] ?? "",
            saleDate: sale['date'] ?? "",
            status: sale['status'] ?? "",
            managerName: sale['user'] ?? "",
            openingBalance: sale['openingBalance'] ?? "0.0",
            closingBalance: sale['closingBalance'] ?? "0.0",
          );
    if (isNotSubmitted) {
      ref.read(editnonfuelsaleCal.notifier).state = true;
    } else {
      ref.read(editnonfuelsaleCal.notifier).state = false;

      ref.invalidate(getFuelSaleDetailsProvider);
    }

    Utils.printLog(" Rejected Remark ${sale['rejectedRemark']}");

    if (sale['status'] == "Rejected") {
      Utils.showAnimatedBottomDialog(
        context: context,
        header: "",
        child: ViewRejectedSalesCalculationBottomSheet(
          saleId: sale['id'] ?? "",
          saleDate: sale['date'] ?? "",
          status: sale['status'] ?? "",
          managerName: sale['user'] ?? "",
          openingBalance: sale['openingBalance'] ?? "0.0",
          closingBalance: sale['closingBalance'] ?? "0.0",
          shiftList: sale['rejectedRemark'],
        ),
      );
    } else {
      NavUtil.navigateToPushScreen(context, screen);
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Approved":
        return Colors.green;
      case "Not Submitted":
        return Constant.RED_PRIMARY;
      default:
        return Colors.black;
    }
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "Error loading data",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}

class _SelectionField extends StatelessWidget {
  final String title;
  final List<String> items;
  final String? selectedValue;
  final bool selectedFilter;
  final Function(String?) onItemSelected;

  const _SelectionField({
    required this.title,
    required this.items,
    required this.selectedValue,
    required this.selectedFilter,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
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
        height: Constant.CONTAINER_SIZE_38,
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_12,
          vertical: Constant.SIZE_10,
        ),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? Constant.GREEN_SECONDARY
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            /// CLOSE / DROPDOWN ICON
            GestureDetector(
              onTap: selectedFilter
                  ? () {
                      /// VERY IMPORTANT:
                      /// Must send null (not '') to clear properly
                      onItemSelected(null);
                    }
                  : null,
              child: SizedBox(
                height: Constant.SIZE_10,
                width: Constant.SIZE_10,
                child: SvgPicture.asset(
                  selectedFilter
                      ? ImageAndSvgUtils.CLOSE_SVG
                      : ImageAndSvgUtils.ARROW_DOWN_SVG,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
