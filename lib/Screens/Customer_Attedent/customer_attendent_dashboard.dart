import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/non_fuel_sale_list.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/notifications/notification_list.dart';
// import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/non_fule_sale_list.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/onshift_screen.dart';
import 'package:efuelsoft/provider/common_Provider/dropdownnotifier.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/dropdown_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:table_calendar/table_calendar.dart';

class CustomerAttendentDashboardScreen extends ConsumerStatefulWidget {
  CustomerAttendentDashboardScreen({super.key});

  @override
  ConsumerState<CustomerAttendentDashboardScreen> createState() =>
      _CustomerAttendentDashboardScreenState();
}

class _CustomerAttendentDashboardScreenState
    extends ConsumerState<CustomerAttendentDashboardScreen> {
  DateTime _focusedDay = DateTime.now();

  DateTime _selectedDay = DateTime.now();

  CalendarFormat _calendarFormat = CalendarFormat.month;

  // Define highlighted dates
  List<DateTime> presentDays = [
    DateTime(2025, 2, 10),
    DateTime(2025, 2, 11),
    DateTime(2025, 2, 12),
    DateTime(2025, 2, 13),
    DateTime(2025, 2, 14),
  ];

  List<DateTime> leaveDays = [
    DateTime(2025, 2, 9),
    DateTime(2025, 2, 15),
  ];

  List<DateTime> approvedLeaveDays = [
    DateTime(2024, 10, 9),
    DateTime(2024, 10, 10),
  ];

  // Available years for the dropdown
  final List<int> _years = List.generate(11, (index) => 2020 + index);

  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData();
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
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
          child: SingleChildScrollView(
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
                          CreditScreen()),
                      _buildGridItem(
                        context,
                        "Approved Request",
                        ImageAndSvgUtils.CREDIT_APPROVE1_SVG,
                        Color(0xFFCBEAFF),
                        ApprovedRequestList(),
                        showBadge: true,
                      ),
                      _buildGridItem(
                          context,
                          "Non-fuel Sale",
                          ImageAndSvgUtils.STORES_SVG,
                          Color(0xFFFFE1CB),
                          NonFuelSaleList()),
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
                  decoration: AppStyles.listCardContainerDecoration(context),
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    children: [
                      _buildLegend(context),
                      const SizedBox(height: 5),
                      _buildCustomHeader(),
                      const SizedBox(height: 5),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: 0,
                              maxHeight: constraints.maxHeight,
                            ),
                            child: _buildCalendar(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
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
                        "Karan Karthick",
                        style: AppStyles.customTextStyle(context,
                            Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        "Customer Attendant",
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
                                onPressed: () {
                                  ref.invalidate(getApprovalListProvider);

                                  NavUtil.navigateToWithReplacement(
                                      context, LoginScreen());
                                },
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

// }
  Widget _buildGridItem(context, String title, icon, Color color, screen,
      {bool showBadge = false}) {
    return GestureDetector(
      onTap: () {
//         if(title=="Approved Request" || title =="Non-fuel Sale"){
// Utils.showToasts("The feature is under development.", context, ToastGravity.CENTER);
//         }else{
        ref.invalidate(selectedCreditRequestTypeProvider);
        ref.invalidate(selectedCreditStockProvider);
        ref.invalidate(selectedCreditMonthProvider);
        ref.invalidate(selectedFilterProvider);
        ref.invalidate(selectedStatusProvider);
        ref.invalidate(selectedsearchData);
        ref.invalidate(selectedPendingCreditProvider);
        ref.invalidate(selectedCreditCustomerProvider);
        ref.invalidate(getApproved_request_list_Provider);

        NavUtil.navigateToPushScreen(context, screen);
        // }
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
                    color: Constant.BLACK_PRIMARY,
                    // colorFilter:ColorFilter.mode(color, blendMode)
                    width: 38,
                    height: 38,
                  ),
                  // Icon(icon, size: 40, color: Colors.black),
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
      // crossAxisAlignment: CrossAxisAlignment.start,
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
                });
              },
            ),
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

  // Widget _buildCell(DateTime day, Color color) {
  //   return Center(
  //     child: Container(
  //       margin: EdgeInsets.zero,
  //       padding: EdgeInsets.zero,
  //       width: 50,
  //       height: 50,
  //       decoration: BoxDecoration(
  //         color: color,
  //         shape: BoxShape.rectangle,
  //         // borderRadius: BorderRadius.circular(10),
  //       ),
  //       child: Center(
  //         child: Text(
  //           '${day.day}',
  //           style: AppStyles.customTextStyle(
  //             context,
  //             const Color(0xFFFFFFFF),
  //             FontWeight.w400,
  //             Constant.CONTAINER_SIZE_12,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // // Calendar Widget
  // Widget _buildCalendar() {
  //   return TableCalendar(
  //     daysOfWeekHeight: 50,
  //     rowHeight: 50,
  //     firstDay: DateTime.utc(2020, 1, 1),
  //     lastDay: DateTime.utc(2030, 12, 31),
  //     focusedDay: _focusedDay,
  //     calendarFormat: _calendarFormat,
  //     selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
  //     startingDayOfWeek: StartingDayOfWeek.sunday,
  //     headerVisible: false,
  //     daysOfWeekStyle: DaysOfWeekStyle(
  //       decoration: BoxDecoration(
  //         color: const Color(0xFFACE1C7),
  //         shape: BoxShape.rectangle,
  //         borderRadius: BorderRadius.circular(5),
  //         border: Border.all(color: Colors.grey.shade300),
  //       ),
  //       weekdayStyle: const TextStyle(
  //           fontWeight: FontWeight.w400,
  //           color: Constant.BLACK_PRIMARY,
  //           fontSize: 10),
  //       weekendStyle: const TextStyle(
  //           fontWeight: FontWeight.w400,
  //           color: Constant.BLACK_PRIMARY,
  //           fontSize: 10),
  //     ),
  //     calendarStyle: CalendarStyle(
  //       cellMargin: EdgeInsets.zero,
  //       selectedDecoration: BoxDecoration(
  //         color: Colors.blue,
  //         shape: BoxShape.rectangle,
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       todayDecoration: BoxDecoration(
  //         color: Colors.green,
  //         shape: BoxShape.rectangle,
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       defaultDecoration: BoxDecoration(
  //         shape: BoxShape.rectangle,
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //     ),
  //     onDaySelected: (selectedDay, focusedDay) {
  //       setState(() {
  //         _selectedDay = selectedDay;
  //         _focusedDay = focusedDay;
  //       });
  //     },
  //   );
  // }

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
}
