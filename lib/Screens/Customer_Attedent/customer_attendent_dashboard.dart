import 'package:efuelsoft/common/app_imports.dart';

class CustomerAttendentDashboardScreen extends ConsumerStatefulWidget {
  const CustomerAttendentDashboardScreen({super.key});

  @override
  ConsumerState<CustomerAttendentDashboardScreen> createState() =>
      _CustomerAttendentDashboardScreenState();
}

class _CustomerAttendentDashboardScreenState
    extends ConsumerState<CustomerAttendentDashboardScreen> {
  DateTime _selectedDay = DateTime.now();

  final CalendarFormat _calendarFormat = CalendarFormat.month;

  // Available years for the dropdown
  final List<int> _years = List.generate(11, (index) => 2020 + index);

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userEmail = "";
  String userName = "";
  String userRole = "";
  String profile = "";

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
    final pic =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userEmail = email;
      userName = name;
      userRole = role;
      profile = pic;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
    });
  }

  int? _selectedMonthIndex;

  DateTime _focusedDay = DateTime.now();
  String _selectedMonth = DateFormat.MMMM().format(DateTime.now());
  final int _selectedYear = DateTime.now().year;
  bool _isLoading = false;
  List<DateTime> presentDays = [];
  List<DateTime> leaveDays = [];
  List<DateTime> approvedLeaveDays = [];

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.dboardNonFuelSaleUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardNonFuelSaleProvider(params));

    final params2 = jsonEncode({
      'userId': loginUserId,
      'year': _selectedYear.toString(),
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
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            "HOME",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          centerTitle: true,
          actions: [
            GestureDetector(
              onTap: () async {
                await showProfileDialogueBox(context, () async {});
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(
                  "https://randomuser.me/api/portraits/men/45.jpg",
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                NavUtil.navigateToPushScreen(context, NotificationScreen());
              },
              child: SvgPicture.asset(
                ImageAndSvgUtils.NOTIFICATION_SVG,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 12),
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.2,
                          children: [
                            _buildGridItem(
                                context,
                                "Shift",
                                ImageAndSvgUtils.PERSION_SHIFT_SVG,
                                const Color(0xFFCBDBFF),
                                OnShiftScreen()),
                            _buildGridItem(
                                context,
                                "Credit",
                                ImageAndSvgUtils.CREDIT_CARD_SVG,
                                const Color(0xFFFFF1CB),
                                const CreditScreen()),
                            _buildGridItem(
                              context,
                              "Approved Request",
                              ImageAndSvgUtils.CREDIT_APPROVE1_SVG,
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
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Attendance",
                            style: AppStyles.customTextStyle(
                                context,
                                const Color(0xFF000000),
                                FontWeight.w600,
                                Constant.CONTAINER_SIZE_24),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                      Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Column(
                          children: [
                            _buildLegend(context),
                            const SizedBox(height: 5),
                            _buildCustomHeader(),
                            const SizedBox(height: 5),
                            attendanceDetailsAsync.when(
                              data: (attendanceData) {
                                final data = attendanceData.data;

                                presentDays.clear();
                                leaveDays.clear();
                                approvedLeaveDays.clear();

                                for (var status in data!.statusList!) {
                                  final parsedDate =
                                      DateTime.tryParse(status.date ?? '');
                                  if (parsedDate != null) {
                                    if (status.status == "Present") {
                                      presentDays.add(parsedDate);
                                    } else if (status.status ==
                                        "Leave Pending") {
                                      leaveDays.add(parsedDate);
                                    } else if (status.status ==
                                        "Approved Leave") {
                                      approvedLeaveDays.add(parsedDate);
                                    }
                                  }
                                }

                                return _buildCalendar();
                              },
                              loading: () => Center(child: ColorLoader3()),
                              error: (err, stack) => Text('Error: $err'),
                            )
                          ],
                        ),
                      ),
                      profitAndLossAsyncValue.when(
                        data: (model) {
                          final fullDataList = model.data ?? [];

                          final months = fullDataList
                              .map((e) => e.month)
                              .whereType<String>()
                              .toList();

                          final profitLossData = fullDataList
                              .map((monthData) => monthData.product!
                                  .fold<double>(0,
                                      (sum, p) => sum + (p.totalAmount ?? 0)))
                              .toList();

                          final maxY =
                              profitLossData.reduce((a, b) => a > b ? a : b);

                          return SingleChildScrollView(
                            child: Column(
                              children: [
                                Container(
                                  decoration:
                                      AppStyles.listCardContainerDecoration(
                                          context),
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 16.0, vertical: 10),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  child: Column(
                                    children: [
                                      SizedBox(
                                          height: Constant.CONTAINER_SIZE_12),
                                      _ProfitLossChart(
                                        months: months,
                                        profitLossData: profitLossData,
                                        maxY: maxY,
                                        selectedIndex: _selectedMonthIndex,
                                        onMonthSelected: (index) {
                                          setState(() =>
                                              _selectedMonthIndex = index);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: Constant.CONTAINER_SIZE_16),
                              ],
                            ),
                          );
                        },
                        loading: () => Center(child: ColorLoader3()),
                        error: (_, __) => _buildErrorWidget(context),
                      )
                    ],
                  ),
                ),
                if (_isLoading) Center(child: ColorLoader3())
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> showProfileDialogueBox(
    BuildContext context,
    VoidCallback onConfirm,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          surfaceTintColor: Constant.WHITE_PRIMARY,
          insetPadding: EdgeInsets.all(Constant.SIZE_15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: double.infinity,
                  color: Constant.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          // await showCustomDialogueBox(context, () async {});
                        },
                        child: Container(
                          height: 100,
                          width: 100,
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundImage: NetworkImage(
                              "https://randomuser.me/api/portraits/men/45.jpg",
                            ),
                          ),
                        ),
                      ),
                      Text(
                        userName,
                        style: AppStyles.customTextStyle(context,
                            Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        userRole,
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 16),
                        textAlign: TextAlign.left,
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        "7892741730",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 16),
                        textAlign: TextAlign.left,
                      ),
                      const SizedBox(height: 20.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: SizedBox(
                              child: ElevatedButton.icon(
                                onPressed: _submitUpdate,
                                style: AppStyles.alertBoxButtonStyle(),
                                icon: const Icon(
                                  Icons.logout,
                                  color: Constant.WHITE_PRIMARY,
                                ),
                                label: Text(
                                  'Logout',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.WHITE_PRIMARY,
                                      FontWeight.w500,
                                      16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    Utils.printLog("Bottom cloase button clicked");
                    NavUtil.onBackPressed(context);

                    // Ensures closing the modal bottom sheet
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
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
              )
            ],
          ),
        );
      },
    );
  }

  void _submitUpdate() async {
    setState(() => _isLoading = true);

    try {
      final params = {'partUrl': NetworkUrl.logoutApiUrl};

      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message!, context, ToastGravity.CENTER);

        if (mounted) {
          setState(() => _isLoading = false);
          NavUtil.clearAndNavigateTo(context, const LoginScreen());
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildGridItem(context, String title, icon, Color color, screen,
      {bool showBadge = false}) {
    return GestureDetector(
      onTap: () {
        ref.invalidate(selectedCreditRequestTypeProvider);
        ref.invalidate(selectedCreditStockProvider);
        ref.invalidate(selectedCreditMonthProvider);
        ref.invalidate(selectedFilterProvider);
        ref.invalidate(selectedStatusProvider);
        ref.invalidate(selectedsearchData);
        ref.invalidate(selectedPendingCreditProvider);
        ref.invalidate(selectedCreditCustomerProvider);
        ref.invalidate(getApprovedRequestProvider);
        NavUtil.navigateToPushScreen(context, screen);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    icon,
                    colorFilter: const ColorFilter.mode(
                      Constant.BLACK_PRIMARY,
                      BlendMode.srcIn,
                    ),
                    width: title == "Credit" ? 25 : 38,
                    height: title == "Credit" ? 25 : 38,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ],
              ),
            ),
            if (showBadge)
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Legend (Present, Leave, Approved Leave)
  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildLegendItem(context, "Present", Colors.green),
        const SizedBox(width: 12),
        _buildLegendItem(context, "Leave", Colors.lightGreen),
        const SizedBox(width: 12),
        _buildLegendItem(context, "Approved leave", Colors.greenAccent),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String text, Color color) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 5),
        Text(text,
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_PRIMARY, FontWeight.w400, 12)),
      ],
    );
  }

  Widget _buildCustomHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: RoleDropdown<int>(
              roles: _years,
              placeholder: DateTime.now().year.toString(),
              display: (year) => year.toString(),
              getId: (year) => year.toString(),
              selectedValueProvider: selectedYearProvider,
            ),
          ),
        ),
        Row(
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
              padding: const EdgeInsets.only(bottom: 1.0),
              child: Text(
                _getMonthName(_focusedDay.month),
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w400,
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
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      daysOfWeekHeight: 32,
      rowHeight: 50,
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      startingDayOfWeek: StartingDayOfWeek.sunday,
      headerVisible: false,
      daysOfWeekStyle: DaysOfWeekStyle(
        decoration: BoxDecoration(
          color: const Color(0xFFACE1C7),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey.shade300),
        ),
        weekdayStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            color: Constant.BLACK_PRIMARY,
            fontSize: 10),
        weekendStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            color: Constant.BLACK_PRIMARY,
            fontSize: 10),
      ),
      calendarStyle: CalendarStyle(
        cellMargin: EdgeInsets.zero,
        cellPadding: EdgeInsets.zero,
        selectedDecoration: const BoxDecoration(
          color: Color(0xFF268F5D),
          shape: BoxShape.rectangle,
        ),
        selectedTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFFFFFFF),
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        outsideTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFC6C6C6),
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        todayTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFFFFFFF),
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        weekendTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        disabledTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFC6C6C6),
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        defaultTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        todayDecoration: const BoxDecoration(
          color: Constant.blue,
          shape: BoxShape.rectangle,
        ),
        defaultDecoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          if (isSameDay(day, DateTime.now())) {
            // If today, apply the todayTextStyle and todayDecoration manually
            return _buildCell(day, const Color(0xFF268F5D), true);
          } else if (presentDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, const Color(0xFF268F5D)); // Present days
          } else if (leaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, const Color(0xFF59C290)); // Leave days
          } else if (approvedLeaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Colors.red); // Approved leave
          }
          return null;
        },
      ),
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
      },
    );
  }

// Custom function to build highlighted cells
  Widget _buildCell(DateTime day, Color color, [bool isToday = false]) {
    return Center(
      child: Container(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        width: 50,
        height: 50,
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
                    fontWeight: FontWeight.w400,
                  )
                : AppStyles.customTextStyle(
                    context,
                    const Color(0xFFFFFFFF),
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_12,
                  ),
          ),
        ),
      ),
    );
  }

  // Helper method to get month name
  String _getMonthName(int month) {
    List<String> monthNames = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return monthNames[month - 1];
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

class _ProfitLossChart extends StatelessWidget {
  final List<String> months;
  final List<double> profitLossData;
  final double maxY;
  final int? selectedIndex;
  final Function(int) onMonthSelected;

  const _ProfitLossChart({
    required this.months,
    required this.profitLossData,
    required this.maxY,
    required this.selectedIndex,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final baseMaxY = maxY == 0 ? 10000 : maxY;
    final roundedMaxY = ((baseMaxY / 30000).ceil()) * 30000;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Amount header + Chart row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Amount header, rotated, centered vertically
            Container(
              height: 200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'Amount',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1.7,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: roundedMaxY.toDouble(),
                    minY: 0,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(),
                      touchCallback: (event, response) {
                        if (!event.isInterestedForInteractions ||
                            response?.spot == null) return;
                        final index = response!.spot!.touchedBarGroupIndex;
                        if (index >= 0 && index < months.length) {
                          onMonthSelected(index);
                        }
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          interval: 30000,
                          getTitlesWidget: (value, _) {
                            if (value == 0) {
                              return Text(
                                '0',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_12,
                                ),
                              );
                            } else if (value % 30000 == 0) {
                              return Text(
                                '${(value / 1000).toInt()}k',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_12,
                                ),
                              );
                            } else {
                              return const SizedBox.shrink();
                            }
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            final index = value.toInt();
                            if (index >= months.length) {
                              return const SizedBox.shrink();
                            }
                            final isSelected = selectedIndex == index;
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                months[index].substring(0, 3),
                                style: TextStyle(
                                  fontSize: Constant.CONTAINER_SIZE_12,
                                  fontWeight: isSelected
                                      ? Constant.FONT_WEIGHT_500
                                      : Constant.FONT_WEIGHT_500,
                                  color: isSelected
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: List.generate(
                      months.length,
                      (i) {
                        final value = profitLossData[i];
                        final isSelected = i == selectedIndex;
                        final isProfit = (value ?? 0) >= 0;

                        return BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: value ?? 0,
                              width: isSelected ? 14 : 10,
                              borderRadius: BorderRadius.circular(4),
                              color: isProfit
                                  ? Constant.GREEN_PRIMARY
                                  : Constant.RED_PRIMARY,
                              rodStackItems: isSelected
                                  ? [
                                      BarChartRodStackItem(
                                        0,
                                        value ?? 0,
                                        Colors.black.withOpacity(
                                            0.1), // light highlight underlay
                                      ),
                                    ]
                                  : [],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Months header centered under chart
        SizedBox(
          height: 30,
          child: Center(
            child: Text(
              'Months',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
