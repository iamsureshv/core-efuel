import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/view_cso_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CSOReportsList extends ConsumerStatefulWidget {
  const CSOReportsList({super.key});
  @override
  ConsumerState<CSOReportsList> createState() => _CSOReportsListState();
}

class _CSOReportsListState extends ConsumerState<CSOReportsList> {
  int? petrolPumpId;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.csoReportsUrl,
    });

    final csoReports = ref.watch(getCSOReportsProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getCSOReportsProvider);
        },
        child: Scaffold(
          appBar: CustomAppBar(
            leading: IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
              onPressed: () =>
                  NavUtil.navigateToPushScreen(context, const DrawerScreen()),
            ),
            title: "CSO Reports",
            backgroundColor: Constant.WHITE_SECONDARY,
          ),
          backgroundColor: Constant.WHITE_SECONDARY,
          body: csoReports.when(
            loading: () => Center(child: ColorLoader3()),
            error: (error, _) => _buildErrorText(context, error),
            data: (data) => _buildReportList(context, data),
          ),
        ),
      ),
    );
  }

  Widget _buildReportList(
      BuildContext context, List<CSOReportsListModel> data) {
    if (data.isEmpty) {
      return _buildMessageText(context, "No Data Found");
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final month = data[index];
        return _buildMonthCard(context, month);
      },
    );
  }

  Widget _buildMonthCard(BuildContext context, CSOReportsListModel month) {
    final serialNo = month.serialNos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: GestureDetector(
        onTap: () => _handleMonthTap(context, month.month ?? "", serialNo),
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context),
          child: ListTile(
            title: Text(
              month.month ?? "",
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

  void _handleMonthTap(
      BuildContext context, String month, SerialNos? serialNos) {
    if (serialNos == null ||
        (serialNos.firstHalf == null && serialNos.secondHalf == null)) {
      // No report exists for this month, navigate to add screen
      NavUtil.navigateToPushScreen(
        context,
        CSOReportTabScreen(
          isEdit: false,
          selectedTab: ReportPeriod.firstHalf,
          selectedMonth: month,
        ),
      );
    } else {
      // Determine which tab to use
      late ViewReportPeriod selectedTab;
      late String serialNo;

      if (serialNos.firstHalf != null) {
        selectedTab = ViewReportPeriod.firstHalf;
        serialNo = serialNos.firstHalf!;
      } else if (serialNos.secondHalf != null) {
        selectedTab = ViewReportPeriod.secondHalf;
        serialNo = serialNos.secondHalf!;
      } else {
        return;
      }

      ref.invalidate(viewCSOReportsProvider);
      NavUtil.navigateToPushScreen(
        context,
        ViewCsoReportScreen(
          isEdit: true,
          serialNo: serialNo,
          selectedMonth: month,
          selectedTab: selectedTab,
        ),
      );
    }
  }

  Widget _buildMessageText(BuildContext context, String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildErrorText(BuildContext context, Object error) {
    return _buildMessageText(context, "Error loading data");
  }
}
