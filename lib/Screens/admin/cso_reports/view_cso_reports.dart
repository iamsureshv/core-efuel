import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/common/app_imports.dart';

enum ViewReportPeriod { firstHalf, secondHalf }

class ViewCsoReportScreen extends ConsumerStatefulWidget {
  const ViewCsoReportScreen({
    super.key,
    required this.isEdit,
    required this.serialNo,
    required this.selectedMonth,
    required this.selectedTab,
  });

  final bool isEdit;
  final String serialNo;
  final String selectedMonth;
  final ViewReportPeriod selectedTab;

  @override
  ConsumerState<ViewCsoReportScreen> createState() =>
      _ViewCsoReportScreenState();
}

class _ViewCsoReportScreenState extends ConsumerState<ViewCsoReportScreen> {
  ViewReportPeriod selectedTab = ViewReportPeriod.firstHalf;

  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    selectedTab = widget.selectedTab;
    Utils.printLog("Message : ${widget.serialNo}");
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

  ReportPeriod mapToReportPeriod(ViewReportPeriod viewPeriod) {
    switch (viewPeriod) {
      case ViewReportPeriod.firstHalf:
        return ReportPeriod.firstHalf;
      case ViewReportPeriod.secondHalf:
        return ReportPeriod.secondHalf;
      default:
        throw Exception("Unknown ViewReportPeriod: $viewPeriod");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'serialNo': widget.serialNo,
      'partUrl': NetworkUrl.viewCsoReportsUrl,
    });

    final fuelTypes = ref.watch(viewCSOReportsProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "CSO Reports Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              fuelTypes.whenOrNull(data: (data) {
                DateTime? fromDate = _parseDate(data.fromDate);
                DateTime? toDate = _parseDate(data.toDate);
                Utils.printLog(
                    "message fuel serial number : ${data.serialNumber ?? ""}");

                bool isFirstHalfData = toDate != null && toDate.day <= 15;
                bool isSecondHalfData = fromDate != null && fromDate.day >= 16;

                bool isEdit = false;
                ViewReportPeriod tabToOpen = selectedTab;
                bool disableFirstHalf = false;
                bool disableSecondHalf = false;

                // --- CASE 1: First half selected and has data -> Edit mode
                if (selectedTab == ViewReportPeriod.firstHalf &&
                    isFirstHalfData) {
                  isEdit = true;
                  tabToOpen = ViewReportPeriod.firstHalf;
                }

                // --- CASE 2: Second half selected but NO data -> Check first half
                else if (selectedTab == ViewReportPeriod.secondHalf &&
                    !isSecondHalfData) {
                  if (isFirstHalfData) {
                    // Create mode for second half, disable first
                    isEdit = false;
                    tabToOpen = ViewReportPeriod.secondHalf;
                    disableFirstHalf = true;
                  }
                }

                // --- CASE 3: First half selected but NO data -> Check second half
                else if (selectedTab == ViewReportPeriod.firstHalf &&
                    !isFirstHalfData) {
                  if (isSecondHalfData) {
                    // Create mode for first half, disable second
                    isEdit = false;
                    tabToOpen = ViewReportPeriod.firstHalf;
                    disableSecondHalf = true;
                  }
                }

                // --- CASE 4: Second half selected and has data -> Edit mode
                else if (selectedTab == ViewReportPeriod.secondHalf &&
                    isSecondHalfData) {
                  isEdit = true;
                  tabToOpen = ViewReportPeriod.secondHalf;
                }

                // Instead of directly using selectedTab
                final effectiveTab = (disableFirstHalf &&
                        tabToOpen == ViewReportPeriod.firstHalf)
                    ? ViewReportPeriod.secondHalf
                    : tabToOpen;

                return NavUtil.navigateToPushScreen(
                  context,
                  CSOReportTabScreen(
                    fuelData: data,
                    isEdit: isEdit,
                    selectedMonth: widget.selectedMonth,
                    selectedTab: mapToReportPeriod(effectiveTab),
                    disableFirstHalf: disableFirstHalf,
                    disableSecondHalf: disableSecondHalf,
                  ),
                );
              });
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
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(
                              () => selectedTab = ViewReportPeriod.firstHalf);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == ViewReportPeriod.firstHalf
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'First Half',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == ViewReportPeriod.firstHalf
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(
                              () => selectedTab = ViewReportPeriod.secondHalf);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == ViewReportPeriod.secondHalf
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Second Half',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == ViewReportPeriod.secondHalf
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// Content
              Expanded(
                child: fuelTypes.when(
                  data: (data) {
                    if (data == null) {
                      return _buildNoData(context);
                    }
                    Utils.printLog("serialNo : ${data.serialNumber??""}");
                    // Parse dates from response
                    DateTime? fromDate = _parseDate(data.fromDate);
                    DateTime? toDate = _parseDate(data.toDate);

                    // Determine half of data
                    bool isFirstHalfData = toDate != null && toDate.day <= 15;
                    bool isSecondHalfData =
                        fromDate != null && fromDate.day >= 16;

                    // Logic: if user clicks tab but data does not belong to that half -> show No Data Found
                    if ((selectedTab == ViewReportPeriod.firstHalf &&
                            !isFirstHalfData) ||
                        (selectedTab == ViewReportPeriod.secondHalf &&
                            !isSecondHalfData)) {
                      return _buildNoData(context);
                    }

                    return _buildReportDetails(context, data);
                  },
                  loading: () => Center(child: ColorLoader3()),
                  error: (error, stackTrace) => Center(
                    child: Text(
                      "Error loading data",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoData(BuildContext context) {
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

  Widget _buildReportDetails(BuildContext context, ViewCsoListModel data) {
    Utils.printLog("data is ${data.serialNumber}");
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date & S.No',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 10),
                _buildDetailRow('Date From', data.fromDate ?? 'N/A'),
                const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                _buildDetailRow('Date To', data.toDate ?? 'N/A'),
                const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                _buildDetailRow('Serial Number', data.serialNumber.toString()),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            children: data.csoDetailResponse!.map((item) {
              return Container(
                decoration: AppStyles.cardContainerDecoration(context),
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Fuel Type', item.fuelType ?? 'N/A'),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow(
                        'Opening Stock', item.openingStock.toString()),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow('Receipt', item.receipt.toString()),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow('Total', item.total.toString()),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow('Sale Stock', item.sale.toString()??"-"),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow('Balance', item.balance.toString()),
                    const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                    _buildDetailRow('Shortage', item.shortage.toString()),
                  ],
                ),
              );
            }).toList(),
          ),
        )
      ],
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(
            ":",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null) return null;
    try {
      return DateFormat("dd/MM/yyyy").parse(dateStr);
    } catch (e) {
      return null;
    }
  }
}
