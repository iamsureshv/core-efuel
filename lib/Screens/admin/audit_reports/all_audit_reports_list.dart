import 'package:efuelsoft/Screens/admin/audit_reports/view_month_audit_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';

class AllAuditReportsList extends ConsumerStatefulWidget {
  const AllAuditReportsList({super.key});

  @override
  AllAuditReportsListState createState() => AllAuditReportsListState();
}

class AllAuditReportsListState extends ConsumerState<AllAuditReportsList> {
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getAllAuditReportsUrl,
    });

    final nonFuelSaleDetails = ref.watch(getAllAuditReportProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getAllAuditReportProvider);
        },
        child: Scaffold(
          appBar: CustomAppBar(
            leading: IconButton(
              onPressed: () {
                NavUtil.navigateToWithReplacement(
                    context, const DrawerScreen());
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            ),
            title: "Audit Reports",
            backgroundColor: Constant.WHITE_SECONDARY,
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          floatingActionButton: Padding(
            padding: EdgeInsets.only(bottom: Constant.SIZE_10),
            child: FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  barrierColor: Constant.BLACK_PRIMARY,
                  builder: (context) => const FuelInputDialog(
                    fuelType: '',
                    child: AddNewAuditReportBottomSheet(
                        header: "Add Custom Report Name", isEdit: false),
                  ),
                );
              },
              shape: const CircleBorder(),
              child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
            ),
          ),
          body: Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                Expanded(
                  child: nonFuelSaleDetails.when(
                    data: (data) {
                      debugPrint("Audit Report data: $data");

                      if (data == null) {
                        return Center(
                          child: Text(
                            "No Data Found",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_18),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: data.auditReportTypeList!.length,
                        padding: EdgeInsets.only(
                            top: Constant.SIZE_08,
                            left: Constant.SIZE_05,
                            right: Constant.SIZE_05),
                        itemBuilder: (context, monthIndex) {
                          final month = data.auditReportTypeList![monthIndex];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Constant.SIZE_04,
                                    horizontal: Constant.SIZE_08),
                                child: GestureDetector(
                                  onTap: () {
                                    ref.invalidate(viewComplainesProvider);
                                    NavUtil.navigateToPushScreen(
                                        context,
                                        ViewMonthAuditReportList(
                                            auditType: month));
                                  },
                                  child: Container(
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    child: ListTile(
                                      title: Text(
                                        month ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
                                      ),
                                      trailing: SvgPicture.asset(
                                          ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: ColorLoader3()),
                    error: (error, stackTrace) => Center(
                      child: Text(
                        "Error loading data",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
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
      ),
    );
  }
}
