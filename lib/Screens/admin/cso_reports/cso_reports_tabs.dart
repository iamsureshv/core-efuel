import 'package:efuelsoft/Screens/admin/cso_reports/create_cso_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';

enum ReportPeriod { firstHalf, secondHalf }

class CSOReportTabScreen extends ConsumerStatefulWidget {
  const CSOReportTabScreen({
    super.key,
    required this.isEdit,
    this.fuelData,
    required this.selectedMonth,
  });

  final bool isEdit;
  final ViewCsoListModel? fuelData;
  final String selectedMonth;

  @override
  ConsumerState<CSOReportTabScreen> createState() => _CSOReportTabScreenState();
}

class _CSOReportTabScreenState extends ConsumerState<CSOReportTabScreen> {
  ReportPeriod selectedTab = ReportPeriod.firstHalf;

  bool isFuelSelected = true;
  List<Map<String, dynamic>> selectedFuelTypes = [];
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;
  @override
  void initState() {
    super.initState();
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
        title: widget.isEdit ? "Update CSO Reports" : "Add CSO Reports",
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
                    color: Constant.WHITE_PRIMARY,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            ref.invalidate(selectedImageProvider);

                            setState(
                                () => selectedTab = ReportPeriod.firstHalf);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selectedTab == ReportPeriod.firstHalf
                                    ? Constant.GREEN_PRIMARY
                                    : Colors.transparent,
                            // padding: EdgeInsets.symmetric(horizontal: 5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            'First Half',
                            style: AppStyles.customTextStyle(
                              context,
                              selectedTab == ReportPeriod.firstHalf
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
                            ref.invalidate(selectedImageProvider);
                            ref.invalidate(fuelListProvider);

                            setState(
                                () => selectedTab = ReportPeriod.secondHalf);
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
