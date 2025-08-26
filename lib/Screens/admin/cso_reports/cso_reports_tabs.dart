import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';

enum ReportPeriod { firstHalf, secondHalf }

class CSOReportTabScreen extends ConsumerStatefulWidget {
  const CSOReportTabScreen({
    super.key,
    required this.isEdit,
    this.fuelData,
    required this.selectedMonth,
    required this.selectedTab,
    this.disableFirstHalf = false,
    this.disableSecondHalf = false,
  });

  final bool isEdit;
  final ViewCsoListModel? fuelData;
  final String selectedMonth;
  final ReportPeriod selectedTab;

  final bool disableFirstHalf;
  final bool disableSecondHalf;

  @override
  ConsumerState<CSOReportTabScreen> createState() => _CSOReportTabScreenState();
}

class _CSOReportTabScreenState extends ConsumerState<CSOReportTabScreen> {
  late ReportPeriod selectedTab;

  bool isFuelSelected = true;
  List<Map<String, dynamic>> selectedFuelTypes = [];
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;

  @override
  void initState() {
    super.initState();
    // 👇 Initialize from widget.selectedTab
    selectedTab = widget.selectedTab;

    // 👇 If first half is disabled, force select second half
    if (widget.disableFirstHalf && selectedTab == ReportPeriod.firstHalf) {
      selectedTab = ReportPeriod.secondHalf;
    }

    // 👇 If second half is disabled, force select first half
    if (widget.disableSecondHalf && selectedTab == ReportPeriod.secondHalf) {
      selectedTab = ReportPeriod.firstHalf;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Edit CSO Reports" : "Add CSO Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              if (!widget.isEdit)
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
                          onPressed: widget.disableFirstHalf
                              ? null // 👈 disables the button
                              : () {
                                  ref.invalidate(selectedImageProvider);
                                  setState(() =>
                                      selectedTab = ReportPeriod.firstHalf);
                                },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selectedTab == ReportPeriod.firstHalf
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
                              widget.disableFirstHalf
                                  ? Colors.grey // 👈 grey text if disabled
                                  : (selectedTab == ReportPeriod.firstHalf
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextButton(
                          onPressed: widget.disableSecondHalf
                              ? null // 👈 disables the button
                              : () {
                                  ref.invalidate(selectedImageProvider);
                                  ref.invalidate(fuelListProvider);
                                  setState(() =>
                                      selectedTab = ReportPeriod.secondHalf);
                                },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selectedTab == ReportPeriod.secondHalf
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
                              selectedTab == ReportPeriod.secondHalf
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
              Expanded(
                child: selectedTab == ReportPeriod.firstHalf
                    ? CreateCSOReportScreen(
                        isEdit: widget.isEdit,
                        selectedMonth: widget.selectedMonth,
                        fuelData: widget.fuelData,
                        selectedTab: selectedTab,
                      )
                    : CreateCSOReportScreen(
                        isEdit: widget.isEdit,
                        selectedMonth: widget.selectedMonth,
                        fuelData: widget.fuelData,
                        selectedTab: selectedTab,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
