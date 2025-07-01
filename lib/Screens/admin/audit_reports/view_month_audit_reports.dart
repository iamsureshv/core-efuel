import 'package:efuelsoft/Screens/admin/audit_reports/add_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/audit_reports/add_new_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/audit_reports/view_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';

class ViewMonthAuditReportList extends ConsumerStatefulWidget {
  const ViewMonthAuditReportList({super.key, required this.auditType});

  final String auditType;

  ViewMonthAuditReportListState createState() =>
      ViewMonthAuditReportListState();
}

class ViewMonthAuditReportListState
    extends ConsumerState<ViewMonthAuditReportList> {
  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'auditReportType': widget.auditType,
      'partUrl': NetworkUrl.getAllAuditDateUrl
    });

    final auditReportData = ref.watch(getAuditByDateReportProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.auditType,
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: auditReportData.whenOrNull(
              data: (data) {
                if (data.auditData == null) {
                  return Container();
                }
                return Utils.buildPopupMenus(
                  context: context,
                  color: Constant.BLACK_PRIMARY,
                  menuItems: [
                    PopupMenuEntryData(
                      label: 'Edit',
                      iconAsset: ImageAndSvgUtils.EDIT_SVG,
                      value: 'edit',
                      onTap: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          barrierColor: Colors.black54,
                          builder: (context) => FuelInputDialog(
                            fuelType: '',
                            child: AddNewAuditReportBottomSheet(
                                header: "Update Custom Report Name",
                                auditData: data.auditData,
                                isEdit: true),
                          ),
                        );
                      },
                    ),
                    PopupMenuEntryData(
                      label: 'Remove',
                      iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                      value: 'remove',
                      onTap: () {
                        Utils.showCustomDialogueBox(
                          context: context,
                          title: "Confirm Deletion",
                          message:
                              "Are you sure you want to delete this report? This action cannot be undone.",
                          onConfirm: () async {
                            if (mounted) setState(() => _isLoading = true);
                            final auditID = data.auditData?.id;
                            Utils.printLog("Selected Audit ID $auditID");
                            final params = {
                              'partUrl':
                                  "${NetworkUrl.deleteAuditReportsUrl}?customReportId=$auditID"
                            };

                            final responseData = await ref
                                .read(deleteAuditReportProvider(params).future);

                            final message =
                                responseData.message?.isNotEmpty == true
                                    ? responseData.message
                                    : responseData.error;

                            if (message != null && message.isNotEmpty) {
                              if (mounted) {
                                Utils.showToasts(
                                  message,
                                  // ignore: use_build_context_synchronously
                                  context,
                                  ToastGravity.CENTER,
                                );
                                ref.invalidate(getAllAuditReportProvider);
                                setState(() => _isLoading = false);
                                // ignore: use_build_context_synchronously
                                NavUtil.onBackPressed(context);
                              }
                            } else {
                              if (mounted) setState(() => _isLoading = false);
                            }
                          },
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            Column(
              children: [
                // Month Filter
                SizedBox(
                  height: Constant.CONTAINER_SIZE_50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: ListUtil.monthList.length + 1,
                    itemBuilder: (context, index) {
                      bool isSelected = (index == 0 &&
                              selectedMonth == "All") ||
                          (index > 0 &&
                              selectedMonth == ListUtil.monthList[index - 1]);

                      return GestureDetector(
                        onTap: () {
                          ref.read(selectedMonthProvider.notifier).state =
                              index == 0
                                  ? "All"
                                  : ListUtil.monthList[index - 1];
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isSelected
                                    ? Constant.GREEN_PRIMARY
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            index == 0 ? "All" : ListUtil.monthList[index - 1],
                            style: AppStyles.customTextStyle(
                              context,
                              isSelected
                                  ? Constant.GREEN_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),

                // Data Display
                Expanded(
                  child: auditReportData.when(
                    data: (data) {
                      if (data.datemonthlist == null) {
                        return _noDataWidget(context);
                      }

                      // Build map of month -> list of dates
                      Map<String, List<Map<String, String>>> fullList = {};

                      String month = data.datemonthlist?.month ?? "";
                      List<Map<String, String>> dateList = data
                          .datemonthlist!.dateList!
                          .map((e) => {"date": e.date ?? ""})
                          .where((e) => e["date"]!.isNotEmpty)
                          .toList();

                      // Sort by date descending
                      dateList.sort((a, b) {
                        DateTime dateA =
                            DateFormat("dd/MM/yyyy").parse(a["date"]!);
                        DateTime dateB =
                            DateFormat("dd/MM/yyyy").parse(b["date"]!);
                        return dateB.compareTo(dateA);
                      });

                      fullList[month] = dateList;

                      // Filter by selected month
                      Map<String, List<Map<String, String>>> filteredList = {};
                      if (selectedMonth == "All") {
                        filteredList = fullList;
                      } else {
                        String key = "$selectedMonth-2025";
                        if (fullList.containsKey(key)) {
                          filteredList[key] = fullList[key]!;
                        }
                      }

                      if (filteredList.isEmpty) {
                        return _noDataWidget(context);
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          String monthKey = filteredList.keys.elementAt(index);
                          List<Map<String, String>> dates =
                              filteredList[monthKey]!;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                decoration:
                                    AppStyles.listCardHeaderContainerDecoration(
                                        context),
                                child: Text(
                                  monthKey,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_18,
                                  ),
                                ),
                              ),
                              ...dates.map((item) {
                                return GestureDetector(
                                  onTap: () {
                                    ref.invalidate(
                                        viewAuditReportDetailsProvider);
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      barrierColor: Colors.black54,
                                      builder: (context) => FuelInputDialog(
                                        fuelType: '',
                                        child: ViewAuditReportBottomSheet(
                                            header: widget.auditType,
                                            date: item["date"]!),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    child: ListTile(
                                      title: Text(
                                        Utils.toSlashDateFormat(item["date"]!),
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
                                );
                              }).toList()
                            ],
                          );
                        },
                      );
                    },
                    loading: () => Center(child: ColorLoader3()),
                    error: (err, _) => Center(child: Text("Error: $err")),
                  ),
                ),
              ],
            ),
            if (_isLoading)
              SizedBox(
                child: Center(
                  child: ColorLoader3(),
                ),
              )
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
        child: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              builder: (context) => FuelInputDialog(
                fuelType: '',
                child: AddAuditReportBottomSheet(
                    header: widget.auditType, isEdit: false),
              ),
            );
          },
          shape: const CircleBorder(),
          child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
        ),
      ),
    );
  }

  Widget _noDataWidget(BuildContext context) {
    return Center(
      child: Text(
        "No Data Found",
        style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_18),
      ),
    );
  }
}
