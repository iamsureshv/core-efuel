import 'package:efuelsoft/common/app_imports.dart';

class CustomerAttendentDashboardScreen extends ConsumerStatefulWidget {
  const CustomerAttendentDashboardScreen({super.key});

  @override
  ConsumerState<CustomerAttendentDashboardScreen> createState() =>
      _CustomerAttendentDashboardScreenState();
}

class _CustomerAttendentDashboardScreenState
    extends ConsumerState<CustomerAttendentDashboardScreen> {
  DateTime? _selectedDay = DateTime.now();
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  File? selectedImage;
  int loginUserId = 0;
  int petrolPumpId = 0;
  String userEmail = "";
  String userName = "";
  String userRole = "";
  String userNumber = "";
  String? selectedMonth;
  String? selectedYear = DateTime.now().year.toString();
  bool _isInitialized = false;

  // String profileImage = "";
  late String profileImage = "";

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final email =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.EMAILID);
    final name =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERNAME);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    final phone =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERMOBILE);
    final pic =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);

    final baseImageIssueApi = BaseApiImage.baseImageUrl(pic);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userEmail = email;
      userName = name;
      userNumber = phone;
      userRole = role;
      if (pic != null && pic.isNotEmpty) {
        profileImage = baseImageIssueApi;
      }
      _isInitialized = true;
    });

    if (_isInitialized) {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
      ref
          .read(booleanApprovedReuestProvider.notifier)
          .fetchBooleanApprovedData(petrolPumpId, loginUserId);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    final currentMonthIndex = DateTime.now().month;
    selectedMonth = ListUtil.monthList[currentMonthIndex - 1];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    Utils.printLog("Loading");
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
    final baseImageIssueApi = BaseApiImage.baseImageUrl(profile);

    Utils.printLog("Profile Image $baseImageIssueApi");

    setState(() {
      if (profile != null && profile.isNotEmpty) {
        profileImage = baseImageIssueApi;
      }
    });
  }

  int? _selectedMonthIndex;

  DateTime _focusedDay = DateTime.now();
  String _selectedMonth = DateFormat.MMMM().format(DateTime.now());
  List<DateTime> presentDays = [];
  List<DateTime> leaveDays = [];
  List<DateTime> approvedLeaveDays = [];

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.dboardNonFuelSaleUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardNonFuelSaleProvider(params));

    final params2 = jsonEncode({
      'userId': loginUserId,
      'year': selectedYear,
      'month': _selectedMonth,
      'partUrl': NetworkUrl.dboardAttendanceUrl,
    });

    final attendanceDetailsAsync =
        ref.watch(dashboardAttendanceProvider(params2));

    return WillPopScope(
      onWillPop: () async {
        Utils.showExitConfirmationDialog(context);
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(dashboardAttendanceProvider);
        },
        child: Scaffold(
          appBar: AppBar(
            surfaceTintColor: Constant.transparent,
            backgroundColor: Constant.WHITE_SECONDARY,
            elevation: Constant.SIZE_00,
            automaticallyImplyLeading: false,
            title: SvgPicture.asset(
              ImageAndSvgUtils.LOGO_MAIN_GREEN,
              height: Constant.CONTAINER_SIZE_30,
            ),
            centerTitle: true,
            actions: [
              GestureDetector(
                onTap: () => {
                  setState(() {
                    selectedImage = null;
                  }),
                  _showProfileDialog(),
                },
                child: CircleAvatar(
                  radius: Constant.CONTAINER_SIZE_16,
                  backgroundImage: profileImage.isNotEmpty
                      ? NetworkImage(profileImage)
                      : null,
                  child: profileImage.isEmpty
                      ? Icon(Icons.person, size: Constant.CONTAINER_SIZE_16)
                      : null,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_12),
              GestureDetector(
                onTap: () {
                  NavUtil.navigateToPushScreen(
                      context, const AdminNotificationScreen());
                },
                child: SvgPicture.asset(
                  ImageAndSvgUtils.NOTIFICATION_SVG,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_12),
            ],
          ),
          body: SafeArea(
            child: Container(
              color: Constant.WHITE_SECONDARY,
              height: double.infinity,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_16,
                              vertical: Constant.CONTAINER_SIZE_12),
                          child: GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: Constant.CONTAINER_SIZE_16,
                            mainAxisSpacing: Constant.CONTAINER_SIZE_16,
                            childAspectRatio: 1.2,
                            children: [
                              _buildGridItem(
                                  context,
                                  "Shift",
                                  ImageAndSvgUtils.PERSION_SHIFT_SVG,
                                  const Color(0xFFCBDBFF),
                                  const OnShiftScreen()),
                              _buildGridItem(
                                  context,
                                  "Credit",
                                  ImageAndSvgUtils.CREDIT_CARD_SVG,
                                  const Color(0xFFFFF1CB),
                                  const CreditScreen()),
                              _buildGridItem(
                                context,
                                "Approved Request",
                                ImageAndSvgUtils.APPROVE1_SVG,
                                const Color(0xFFCBEAFF),
                                const ApprovedRequestList(),
                                showBadge: true,
                              ),
                              _buildGridItem(
                                  context,
                                  "Non-fuel Sale",
                                  ImageAndSvgUtils.STORES_SVG,
                                  const Color(0xFFFFE1CB),
                                  const NonFuelSaleList()),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: Constant.CONTAINER_SIZE_20),
                            child: Text(
                              "Attendance",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_600,
                                  Constant.CONTAINER_SIZE_24),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                        Container(
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          margin: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_16,
                              vertical: Constant.SIZE_10),
                          padding: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_16,
                              vertical: Constant.SIZE_10),
                          child: Column(
                            children: [
                              _buildLegend(context),
                              SizedBox(height: Constant.SIZE_05),
                              _buildCustomHeader(),
                              SizedBox(height: Constant.SIZE_05),
                              attendanceDetailsAsync.when(
                                data: (attendanceData) {
                                  final data = attendanceData.data;

                                  presentDays.clear();
                                  leaveDays.clear();
                                  approvedLeaveDays.clear();

                                  for (var status in data!.statusList!) {
                                    Utils.printLog(
                                        "parsedDate:::: $status   status ::: ${status.status}");

                                    final parsedDate =
                                        DateTime.tryParse(status.date ?? '');
                                    Utils.printLog(
                                        "parsedDate:::: $parsedDate   status ::: ${status.status}");
                                    if (parsedDate != null) {
                                      if (status.status == "Present") {
                                        presentDays.add(parsedDate);
                                        Utils.printLog(
                                            "presentDays ::: ${presentDays}");
                                      } else if (status.status == "Leave") {
                                        if (parsedDate
                                            .isAfter(DateTime.now())) {
                                          approvedLeaveDays.add(parsedDate);
                                        }
                                        if (parsedDate
                                            .isBefore(DateTime.now())) {
                                          leaveDays.add(parsedDate);
                                        }
                                      } else if (status.status ==
                                          "Approved Leave") {
                                        approvedLeaveDays.add(parsedDate);
                                      }
                                    }
                                  }

                                  return _buildCalendar();
                                },
                                loading: () =>
                                    const Center(child: ColorLoader3()),
                                error: (err, stack) => Text('Error: $err'),
                              )
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: Constant.CONTAINER_SIZE_20),
                            child: Text(
                              "Non-fuel  Sales Overview",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_600,
                                  Constant.CONTAINER_SIZE_24),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                        Container(
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          margin: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_16,
                              vertical: Constant.SIZE_10),
                          child: Column(
                            children: [
                              SizedBox(height: Constant.CONTAINER_SIZE_16),
                              _buildFilterRow(context),
                              SizedBox(height: Constant.CONTAINER_SIZE_16),
                              Container(
                                child: profitAndLossAsyncValue.when(
                                  data: (model) {
                                    final fullDataList =
                                        (model.data ?? []).where((e) {
                                      if (selectedMonth == null) {
                                        return true; // Show all if no filter
                                      }
                                      return e.month == selectedMonth;
                                    }).toList();
                                    // final fullDataList = model.data ?? [];

                                    final months = fullDataList
                                        .map((e) => e.month)
                                        .whereType<String>()
                                        .toList();

                                    final profitLossData = fullDataList
                                        .map((monthData) => monthData.product!
                                            .fold<double>(
                                                0,
                                                (sum, p) =>
                                                    sum + (p.totalAmount ?? 0)))
                                        .toList();

                                    final rawMaxY = profitLossData
                                        .reduce((a, b) => a > b ? a : b);
                                    final maxY = getRoundedMaxY(rawMaxY);

                                    return SingleChildScrollView(
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: AppStyles
                                                .cardContainerDecoration(
                                                    context),
                                            margin: EdgeInsets.symmetric(
                                              horizontal:
                                                  Constant.CONTAINER_SIZE_16,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  Constant.CONTAINER_SIZE_16,
                                            ),
                                            child: Column(
                                              children: [
                                                NonFuelSaleChart(
                                                  months: months,
                                                  profitLossData:
                                                      profitLossData,
                                                  maxY: maxY,
                                                  selectedMonth:
                                                      selectedMonth ?? "all",
                                                  selectedIndex:
                                                      _selectedMonthIndex,
                                                  onMonthSelected: (index) {
                                                    setState(() =>
                                                        _selectedMonthIndex =
                                                            index);
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                              height:
                                                  Constant.CONTAINER_SIZE_16),
                                        ],
                                      ),
                                    );
                                  },
                                  loading: () =>
                                      const Center(child: ColorLoader3()),
                                  error: (_, __) => _buildErrorWidget(context),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double getRoundedMaxY(double value) {
    if (value <= 0) return 10000;
    double rounded = (value / 10000).ceil() * 10000;
    return rounded > 50000 ? 50000 : rounded;
  }

  Widget _buildFilterRow(BuildContext context) {
    final allMonths = ListUtil.monthList;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: _buildSelectionField(
              context: context,
              title: "Month",
              items: ["All", ...allMonths],
              selectedValue: selectedMonth ?? "All",
              selectedFilter: selectedMonth != null,
              onItemSelected: (value) {
                setState(() {
                  selectedMonth = value == "All" ? null : value;
                  _selectedMonthIndex = null;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    bool? showBorder = true,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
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
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
              border: showBorder == true
                  ? Border.all(
                      color: Constant.BLACK_SECONDARY,
                      width: 0.3,
                    )
                  : null,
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
                GestureDetector(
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
                    child: SvgPicture.asset(
                      ImageAndSvgUtils.ARROW_DOWN_SVG,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showProfileDialog() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Constant.WHITE_PRIMARY,
        surfaceTintColor: Constant.WHITE_PRIMARY,
        insetPadding: EdgeInsets.all(Constant.SIZE_15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height / 2.5,
          child: Center(
            child: ProfileScreen(
              userName: userName,
              userNumber: userNumber,
              profileImage: profileImage,
              loginUserId: loginUserId,
              userRole: userRole,
            ),
          ),
        ),
      ),
    );
    ref.invalidate(getProfileDetailsProvider);
  }

  Widget _buildGridItem(context, String title, icon, Color color, screen,
      {bool showBadge = false}) {
    return GestureDetector(
      onTap: () {
        if (title == "Shift") {
          ref.invalidate(getShiftLitProvider);
        }
        ref.invalidate(selectedCreditRequestTypeProvider);
        ref.invalidate(selectedCreditStockProvider);
        ref.invalidate(selectedCreditMonthProvider);
        ref.invalidate(selectedFilterProvider);
        ref.invalidate(selectedStatusProvider);
        ref.invalidate(selectedsearchData);
        ref.invalidate(selectedPendingCreditProvider);
        ref.invalidate(getApprovedRequestProvider);

        NavUtil.navigateToPushScreen(context, screen);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    icon,
                    width: title == "Credit"
                        ? Constant.CONTAINER_SIZE_25
                        : Constant.CONTAINER_SIZE_38,
                    height: title == "Credit"
                        ? Constant.CONTAINER_SIZE_25
                        : Constant.CONTAINER_SIZE_38,
                  ),
                  SizedBox(height: Constant.SIZE_08),
                  Text(
                    title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ],
              ),
            ),
            if (showBadge) const BooleanApprovedIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildLegendItem(context, "Present", Constant.PRESENT_ATTEDANCE),
        SizedBox(width: Constant.CONTAINER_SIZE_12),
        _buildLegendItem(context, "Leave", Constant.LEAVE_ATTEDANCE),
        SizedBox(width: Constant.CONTAINER_SIZE_12),
        _buildLegendItem(
            context, "Approved leave", Constant.APPROVED_ATTEDANCE),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String text, Color color) {
    return Row(
      children: [
        CircleAvatar(radius: Constant.SIZE_04, backgroundColor: color),
        SizedBox(width: Constant.SIZE_05),
        Text(text,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_12,
            )),
      ],
    );
  }

  Widget _buildCustomHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          flex: 1,
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_40,
            child: _buildSelectionField(
              context: context,
              title: "Select Year",
              items: ListUtil.yearList,
              selectedValue: selectedYear,
              showBorder: false,
              selectedFilter: selectedYear != null ? true : false,
              onItemSelected: (value) {
                Utils.printLog("Selected Year $value");
                setState(() {
                  selectedYear = value;

                  _focusedDay = DateTime(
                      int.tryParse(selectedYear ?? '') ?? DateTime.now().year,
                      1,
                      1);

                  _selectedDay = null;
                  _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                });
              },
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                  child: const Icon(
                    Icons.chevron_left,
                    color: Constant.BLACK_PRIMARY,
                  ),
                  onTap: () {
                    setState(() {
                      _focusedDay =
                          DateTime(_focusedDay.year, _focusedDay.month - 1);
                      _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                    });
                  }),
              Padding(
                padding: EdgeInsets.only(bottom: Constant.SIZE_01),
                child: Text(
                  _getMonthName(_focusedDay.month),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
              GestureDetector(
                child: const Icon(
                  Icons.chevron_right,
                  color: Constant.BLACK_PRIMARY,
                ),
                onTap: () {
                  setState(() {
                    _focusedDay =
                        DateTime(_focusedDay.year, _focusedDay.month + 1);
                    _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      daysOfWeekHeight: Constant.CONTAINER_SIZE_32,
      rowHeight: Constant.CONTAINER_SIZE_50,
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      selectedDayPredicate: (_) => false,
      startingDayOfWeek: StartingDayOfWeek.sunday,
      headerVisible: false,
      availableGestures: AvailableGestures.none,
      daysOfWeekStyle: DaysOfWeekStyle(
        decoration: BoxDecoration(
          color: const Color(0xFFACE1C7),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(Constant.SIZE_05),
          border: Border.all(color: Colors.grey.shade300),
        ),
        weekdayStyle: TextStyle(
            fontWeight: Constant.FONT_WEIGHT_400,
            color: Constant.BLACK_PRIMARY,
            fontSize: Constant.SIZE_10),
        weekendStyle: TextStyle(
            fontWeight: Constant.FONT_WEIGHT_400,
            color: Constant.BLACK_PRIMARY,
            fontSize: Constant.SIZE_10),
      ),
      calendarStyle: CalendarStyle(
        isTodayHighlighted: false,
        cellMargin: EdgeInsets.zero,
        cellPadding: EdgeInsets.zero,
        // No selected decoration because no selection
        selectedDecoration: const BoxDecoration(),
        selectedTextStyle: const TextStyle(),
        outsideTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.GREYISH_BLUE,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: Constant.FONT_WEIGHT_400,
        ),
        todayTextStyle: TextStyle(
          // Remove any special today text style
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: Constant.FONT_WEIGHT_400,
        ),
        weekendTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: Constant.FONT_WEIGHT_400,
        ),
        disabledTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.GREYISH_BLUE,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: Constant.FONT_WEIGHT_400,
        ),
        defaultTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: Constant.FONT_WEIGHT_400,
        ),
        todayDecoration: const BoxDecoration(), // Remove today decoration
        defaultDecoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
        ),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          // Show colors only for Present, Leave, Approved Leave days
          if (presentDays.any((d) => isSameDay(d, day))) {
            Utils.printLog("Present days  $day");
            return _buildCell(day, Constant.PRESENT_ATTEDANCE);
          } else if (leaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.LEAVE_ATTEDANCE);
          } else if (approvedLeaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.APPROVED_ATTEDANCE);
          }
          // For all other days, just show default (no special decoration)
          return null;
        },
      ),
      // Remove onDaySelected callback to disable taps
    );
  }

  Widget _buildCell(DateTime day, Color color, [bool isToday = false]) {
    return Center(
      child: Container(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        width: Constant.CONTAINER_SIZE_50,
        height: Constant.CONTAINER_SIZE_50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.rectangle,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: isToday
                ? TextStyle(
                    fontFamily: 'outfit',
                    color: Colors.white,
                    fontSize: Constant.CONTAINER_SIZE_12,
                    fontWeight: Constant.FONT_WEIGHT_400,
                  )
                : AppStyles.customTextStyle(
                    context,
                    color == Constant.APPROVED_ATTEDANCE
                        ? Constant.BLACK_PRIMARY
                        : Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_12,
                  ),
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    return ListUtil.monthList[month - 1];
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "No Non-fuel sale data available.",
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
