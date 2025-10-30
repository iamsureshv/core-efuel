import 'package:efuelsoft/common/app_imports.dart';

class EmployeeAttendanceListScreen extends ConsumerStatefulWidget {
  const EmployeeAttendanceListScreen(
      {super.key, required this.loginUserId, required this.employeeDetail});
  final EmployeeList employeeDetail;
  final int loginUserId;
  @override
  EmployeeAttendanceListState createState() => EmployeeAttendanceListState();
}

class EmployeeAttendanceListState
    extends ConsumerState<EmployeeAttendanceListScreen> {
  final _dateController = TextEditingController();
  int employeeId = 0;
  String? selectedMonth;
  String? selectedStatus;
  String fullName = "";
  String date = "";

  @override
  void initState() {
    super.initState();
    employeeId = widget.employeeDetail.id ?? 0;
    fullName = widget.employeeDetail.fullName ?? "";
    date = widget.employeeDetail.dateOfJoining ?? "";
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var param2 = jsonEncode({
      'userId': widget.employeeDetail.id ?? 0,
      'partUrl': NetworkUrl.employeeAttendanceUrl,
    });

    final employeeAttendanceList =
        ref.watch(getEmployeeAttendanceProvider(param2));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Attendance Details",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_24)),
                ),
                isScrollControlled: true,
                builder: (context) => DateRangeBottomSheet(
                    screenFrom: "employeeAttendance", userId: employeeId),
              );
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Container(
              color: Constant.WHITE_SECONDARY,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_700,
                              Constant.CONTAINER_SIZE_24,
                            ),
                          ),
                          Text(
                            date,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_18,
                            ),
                          ),
                          SizedBox(height: Constant.SIZE_10),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: Constant.CONTAINER_SIZE_40,
                                  margin:
                                      EdgeInsets.only(bottom: Constant.SIZE_10),
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Select Month",
                                    items: ListUtil.monthList,
                                    selectedValue: selectedMonth,
                                    selectedFilter:
                                        selectedMonth != null ? true : false,
                                    onItemSelected: (value) {
                                      Utils.printLog("Selected Month $value");
                                      ref
                                          .read(selectedFilterProvider.notifier)
                                          .state = value;
                                      setState(() {
                                        selectedMonth = value;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(width: Constant.SIZE_10),
                              Expanded(
                                child: Container(
                                  height: Constant.CONTAINER_SIZE_40,
                                  margin:
                                      EdgeInsets.only(bottom: Constant.SIZE_10),
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Status",
                                    items: ListUtil.shiftAttendanceStatus,
                                    selectedValue: selectedStatus,
                                    selectedFilter:
                                        selectedStatus != null ? true : false,
                                    onItemSelected: (value) {
                                      Utils.printLog("Selected Status $value");
                                      ref
                                          .read(selectedStatusProvider.notifier)
                                          .state = value;
                                      setState(
                                        () {
                                          selectedStatus = value;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ]),
                  ),
                  Expanded(
                    child: employeeAttendanceList.when(
                      data: (data) {
                        final docList = data.attendanceList ?? [];

                        if (docList.isEmpty) {
                          return Center(
                            child: Text(
                              "No attendance data available.",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          );
                        }

                        // Apply filters
                        final filteredList = docList.where((item) {
                          final matchesStatus =
                              selectedStatus == null || selectedStatus!.isEmpty
                                  ? true
                                  : (item.status?.toLowerCase() ==
                                      selectedStatus!.toLowerCase());

                          final matchesMonth =
                              selectedMonth == null || selectedMonth!.isEmpty
                                  ? true
                                  : (() {
                                      if (item.date == null) return false;
                                      try {
                                        final parts = item.date!.split("-");
                                        // Expected format: dd-MM-yyyy
                                        if (parts.length == 3) {
                                          final month =
                                              int.tryParse(parts[1]); // MM
                                          final monthName =
                                              ListUtil.monthList[month! - 1];
                                          return monthName.toLowerCase() ==
                                              selectedMonth!.toLowerCase();
                                        }
                                      } catch (_) {
                                        return false;
                                      }
                                      return false;
                                    })();

                          return matchesStatus && matchesMonth;
                        }).toList();

                        if (filteredList.isEmpty) {
                          return Center(
                            child: Text(
                              "No data matches your filter.",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) =>
                              _buildEmployeeCard(filteredList[index]),
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (err, _) => Center(
                        child: Text(
                          "$err",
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
          ],
        ),
      ),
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
      onTap: () {
        showSelectionBottomSheet(
          context: context,
          title: title,
          items: items,
          selectedFilter: selectedFilter,
          selectedValue: selectedValue,
          onItemSelected: onItemSelected,
        );
      },
      child: Container(
        height: Constant.CONTAINER_SIZE_30,
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.SIZE_10),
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
              child: Text(selectedValue ?? title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis),
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      if (title == "Status") {
                        setState(() {
                          ref.read(selectedStatusProvider.notifier).state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(
                          () {
                            selectedMonth = null;
                            ref.read(selectedFilterProvider.notifier).state =
                                '';
                          },
                        );
                      }
                    },
                    child: SizedBox(
                      height: Constant.SIZE_10,
                      width: Constant.SIZE_10,
                      child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      showSelectionBottomSheet(
                        context: context,
                        title: title,
                        items: items,
                        selectedFilter: selectedFilter,
                        selectedValue: selectedValue,
                        onItemSelected: onItemSelected,
                      );
                    },
                    child: SizedBox(
                      height: Constant.SIZE_10,
                      width: Constant.SIZE_10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(AttendanceList employee) {
    final name = employee.date ?? '';
    final selectedDate = employee.date ?? '';

    final startDate = employee.startDate ?? '';
    final endDate = employee.endDate ?? '';
    final shiftStatus = employee.status ?? '';
    final id = employee.id ?? 0;
    Utils.printLog(" id ::::::: employee ::::: $id");
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
        child: ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(
            Utils.toSlashDateFormat(name ?? ""),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          subtitle: Text(
            startDate ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          onTap: () {
            if (shiftStatus == "InShift" || shiftStatus == "Present") {
              Utils.showAnimatedBottomDialog(
                context: context,
                header: "",
                child: Viewemployeebottomsheet(
                  id: employeeId,
                  startDate: selectedDate,
                  starttime: startDate,
                ),
              );
            } else {
              Utils.showAnimatedBottomDialog(
                context: context,
                header: "Leave Request",
                child: ViewLeavePendingBottomSheet(
                  id: id,
                  userId: widget.loginUserId,
                  startDate: startDate,
                  // endDate: endDate,
                  status: shiftStatus,
                ),
              );
            }
          },
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                shiftStatus,
                style: AppStyles.customTextStyle(
                  context,
                  shiftStatus == 'Present'
                      ? Constant.GREEN_PRIMARY
                      : shiftStatus == 'Leave'
                          ? Constant.RED_PRIMARY
                          : Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_15),
              SvgPicture.asset(
                ImageAndSvgUtils.ARROW_FORWARD_IOS,
                height: Constant.CONTAINER_SIZE_14,
                width: Constant.CONTAINER_SIZE_14,
                color: Constant.BLACK_SECONDARY,
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_10),
            ],
          ),
        ),
      ),
    );
  }
}
