import 'package:efuelsoft/Screens/admin/sales/daily_sales_register/view_registered_sales_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/daily_sales_register_list_model.dart';

class DailySalesRegisterScreen extends ConsumerStatefulWidget {
  const DailySalesRegisterScreen({super.key});

  @override
  ConsumerState<DailySalesRegisterScreen> createState() =>
      _DailySalesRegisterScreenState();
}

class _DailySalesRegisterScreenState
    extends ConsumerState<DailySalesRegisterScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  String? selectedStatus;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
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
    var params = jsonEncode(
        {'id': petrolPumpId, 'partUrl': NetworkUrl.getAllDsrListUrl});

    final selectedMonth = ref.watch(selectedMonthProvider);
    final sales = ref.watch(getDailySalesRegisterProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: Constant.CONTAINER_SIZE_50,
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: ListUtil.monthList.length + 1,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final selectedMonth = ref.watch(selectedMonthProvider);

                        bool isAllSelected =
                            index == 0 && selectedMonth == "All";
                        bool isSelected = index > 0 &&
                            selectedMonth == ListUtil.monthList[index - 1];

                        return GestureDetector(
                          onTap: () {
                            ref.read(selectedMonthProvider.notifier).state =
                                index == 0
                                    ? "All"
                                    : ListUtil.monthList[index - 1];
                          },
                          child: Container(
                            height: Constant.CONTAINER_SIZE_40,
                            margin: EdgeInsets.symmetric(
                                vertical: Constant.SIZE_08,
                                horizontal: Constant.SIZE_10),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: isAllSelected || isSelected
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.transparent,
                                  width: Constant.SIZE_01,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                index == 0
                                    ? "All"
                                    : ListUtil.monthList[index - 1],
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
            ),
            Expanded(
              child: sales.when(
                data: (data) => _buildSaleList(context, data, selectedMonth),
                loading: () => const Center(child: ColorLoader3()),
                error: (_, __) => _buildErrorWidget(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleList(BuildContext context, DailySalesRegisterListModel data,
      String? selectedMonth) {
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
            padding: EdgeInsets.all(Constant.SIZE_08),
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
    ref.invalidate(viewDailyRegisterProvider);
    ref.invalidate(selectedImageProvider);
    ref.invalidate(fuelTypeImageProvider);
    ref.invalidate(getTankAndStockProvider);
    ref.invalidate(getMeterReadingProvider);
    ref.invalidate(getDailySalesProvider);
    Utils.printLog("sale['closingBalance']: ${sale['closingBalance']}");
    final isNotSubmitted = sale['status'] == "Not Submitted";
    final screen = isNotSubmitted
        ? CreateDailySalesRegister(
            isEdit: false,
            salesDate: sale['date']!,
          )
        : ViewDailySalesRegister(
            salesDate: sale['date']!,
          );
    if (isNotSubmitted) {
    } else {
      // ref.invalidate(viewDailyRegisterProvider);
    }

    Utils.printLog(" Rejected Remark ${sale['rejectedRemark']}");

    if (sale['status'] == "Rejected") {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        builder: (context) {
          return ViewRejectedSalesCalculationBottomSheet(
              shiftList: sale['rejectedRemark']);
        },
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
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}
