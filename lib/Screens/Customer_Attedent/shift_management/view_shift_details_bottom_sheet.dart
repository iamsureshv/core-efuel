import 'package:efuelsoft/common/app_imports.dart';

class ViewShiftBottomSheet extends ConsumerStatefulWidget {
  const ViewShiftBottomSheet(
      {super.key,
      required this.id,
      required this.startDate,
      required this.endDate});

  final int id;
  final String? startDate;
  final String? endDate;

  @override
  ViewShiftBottomSheetSheetState createState() =>
      ViewShiftBottomSheetSheetState();
}

class ViewShiftBottomSheetSheetState
    extends ConsumerState<ViewShiftBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'userId': loginUserId,
      'startDate': widget.startDate.toString(),
      'endDate': widget.endDate.toString(),
    });
    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewShiftListProvider(params));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return const Center(child: Text("No shift data available"));
        }
        final shift = shiftList.first;
        return Container(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Shift Start",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF000000), FontWeight.w600, 20)),
                      ),
                      GestureDetector(
                        onTap: () {
                          NavUtil.navigateToPushScreen(
                              context,
                              ImagePreviewPage(
                                imageUrls: [shift.shiftStartSelfie],
                              ));
                        },
                        child: Text("View Photo",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.GREEN_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Date",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(formatDate(shift.shiftStartTime ?? ""),
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Time",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(formatTime(shift.shiftStartTime ?? ""),
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Day",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(shift.shiftStartDay ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Shift End",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF000000), FontWeight.w600, 20)),
                      ),
                      GestureDetector(
                        onTap: () {
                          NavUtil.navigateToPushScreen(
                              context,
                              ImagePreviewPage(
                                imageUrls: [shift.shiftEndSelfie],
                              ));
                        },
                        child: Text("View Photo",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.GREEN_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Date",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(formatDate(shift.shiftEndTime ?? ""),
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Time",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(formatTime(shift.shiftEndTime ?? ""),
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("Day",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                      ),
                      const Text(":"),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Text(shift.shiftEndDay ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: -50,
                right: 12,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedLeaveType = '';
                    });
                    NavUtil.onBackPressed(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 24,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () =>
          SizedBox(height: 350, child: Center(child: ColorLoader3())),
      error: (error, stack) => SizedBox(
        height: 350,
        child: Center(child: Text("Error: $error")),
      ),
    );
  }

  /// Function to format shift start/end time
  String formatDate(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("dd/MM/yyyy");
    return outputFormat.format(dateTime);
  }

  String formatTime(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("hh:mm a");
    return outputFormat.format(dateTime);
  }

  String formatDay(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("EEEE");
    return outputFormat.format(dateTime);
  }
}
