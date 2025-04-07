import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/leave_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/shift_start_and_end_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_leave_pending_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_shift_details_bottom_sheet.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';

class OnShiftScreen extends ConsumerStatefulWidget {
  @override
  _ShiftDateTimePageState createState() => _ShiftDateTimePageState();
}

class _ShiftDateTimePageState extends ConsumerState<OnShiftScreen> {
  String? selectedMonth;
  String? selectedStatus;
  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;
  List<String> statusList = [];
  static final Location _location = Location();
  static LocationData? _locationData;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    loadStatus();
  }

  loadStatus() async {
    final jsonString = await rootBundle.loadString('assets/stub_data/shift_status.json');
    Utils.printLog("Status List $jsonString");
    final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
    final jsonList = List<String>.from(jsonData["shift_status"]);
    setState(() {
      statusList = jsonList;
    });
  }

  Future<void> getLocationData() async {
    try {
      await Utils.checkLocationService(context);
      _locationData = await _location.getLocation();
      double latitude = _locationData!.latitude!;
      double longitude = _locationData!.longitude!;
      Utils.printLog("locationData  :::::::::: $_locationData");
      Utils.printLog(
          "Location fetched: ${_locationData!.latitude!}  ${_locationData!.longitude!}");
      setState(() {
        ref.read(latitudeProvider.notifier).state = latitude;
        ref.read(longitudeProvider.notifier).state = longitude;
      });
    } catch (e) {
      Utils.printLog("Error fetching location data: $e");
    }
  }

  final List<String> months = [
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

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    final shiftListAsync = ref.watch(getShiftLitProvider(""));
    final isLoading = ref.watch(loadingProvider);
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: const Color(0xFFF9F9F9),
        title: Text(
          "Shift",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
      ),
      body: Container(
        color: const Color(0xFFF9F9F9),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Shift Date & Time",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w700,
                            Constant.CONTAINER_SIZE_24,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: _showLeaveRequestBottomSheet,
                          child: Text("Leave Request",
                              style: AppStyles.customUnderLinedTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                              textAlign: TextAlign.end),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.02),
                  // bottom sheet for Month and Status filter
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(
                              bottom: Constant.CONTAINER_SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Month",
                            items: months,
                            selectedValue: selectedMonth,
                            selectedFilter:
                                selectedMonth != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Month $value");
                              ref.read(selectedFilterProvider.notifier).state =
                                  value;
                              setState(() {
                                selectedMonth = value;
                              });
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(
                              bottom: Constant.CONTAINER_SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Status",
                            items: statusList,
                            selectedValue: selectedStatus,
                            selectedFilter:
                                selectedStatus != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Status $value");
                              ref.read(selectedStatusProvider.notifier).state =
                                  value;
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
                  SizedBox(height: height * 0.010),
                  // Shift List
                  Expanded(
                    child: shiftListAsync.when(
                      data: (shiftList) {
                        if (shiftList.isEmpty) {
                          return Center(
                            child: Text(
                              "No shifts available",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          );
                        }

                        // Group shifts by month-year
                        final groupedShifts =
                            <String, List<AttendancesModel>>{};

                        for (var shift in shiftList) {
                          final dateTime = DateFormat("dd-MM-yyyy HH:mm")
                              .parse(shift.startDate!);

                          // final dateTime = DateTime.parse(shift.startDate!);
                          final monthYear = DateFormat("MMMM-yyyy")
                              .format(dateTime); // Example: October-2025

                          if (!groupedShifts.containsKey(monthYear)) {
                            groupedShifts[monthYear] = [];
                          }
                          groupedShifts[monthYear]!.add(shift);
                        }

                        final sortedKeys = groupedShifts.keys.toList()
                          ..sort((a, b) => DateFormat("MMMM-yyyy")
                              .parse(b)
                              .compareTo(DateFormat("MMMM-yyyy").parse(a)));

                        return ListView.builder(
                          padding: EdgeInsets.only(bottom: height * 0.05),
                          itemCount: sortedKeys.length,
                          itemBuilder: (context, index) {
                            final monthYear = sortedKeys[index];
                            final shifts = groupedShifts[monthYear]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  decoration: AppStyles
                                      .listCardHeaderContainerDecoration(
                                          context),
                                  margin: const EdgeInsets.only(
                                    bottom: 10,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 10),
                                    child: Text(
                                      monthYear,
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_400,
                                        18,
                                      ),
                                    ),
                                  ),
                                ),
                                ...shifts.map((shift) => _buildShiftCard(
                                    shift,
                                    shift.id!,
                                    shift.startDate!,
                                    shift.status!,
                                    height)),
                              ],
                            );
                          },
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (error, stack) => Center(
                        child: Text(
                          "$error",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   child: shiftListAsync.when(
                  //     data: (shiftList) {
                  //       if (shiftList.isEmpty) {
                  //         // Show message when no shifts are available
                  //         return Center(
                  //           child: Text(
                  //             "No shifts available",
                  //             style: AppStyles.customTextStyle(
                  //               context,
                  //               Constant.BLACK_SECONDARY,
                  //               FontWeight.w500,
                  //               Constant.CONTAINER_SIZE_20,
                  //             ),
                  //           ),
                  //         );
                  //       }
                  //       return ListView.builder(
                  //         padding: EdgeInsets.only(bottom: height * 0.05),
                  //         itemCount: shiftList.length,
                  //         itemBuilder: (context, index) {
                  //           final shift = shiftList[index];
                  //           return _buildShiftCard(shift, shift.id!,
                  //               shift.startDate!, shift.status!, height);
                  //         },
                  //       );
                  //     },
                  //     loading: () => Center(child: ColorLoader3()),
                  //     error: (error, stack) => Center(
                  //       child: Text(
                  //         "$error",
                  //         style: AppStyles.customTextStyle(
                  //           context,
                  //           Constant.BLACK_PRIMARY,
                  //           FontWeight.w500,
                  //           Constant.CONTAINER_SIZE_16,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            if (isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
      floatingActionButton: shiftListAsync.when(
        data: (shiftList) {
          // Check if any shift has status "Ongoing"
          bool hasOngoingShift =
              shiftList.any((shift) => shift.status == "Ongoing");

          Utils.printLog("Shift Status $hasOngoingShift");

          // Hide button if there's an ongoing shift
          if (hasOngoingShift) {
            return null;
          }

          return SizedBox(
            width: width / 3.5,
            height: Constant.CONTAINER_SIZE_45,
            child: FloatingActionButton(
              onPressed: () {
                ref.invalidate(selectedImageProvider);
                getLocationData();

                showModalBottomSheet(
                  context: context,
                  backgroundColor: Constant.transparent,
                  isScrollControlled: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_20),
                    ),
                  ),
                  builder: (BuildContext context) {
                    return const ShiftStartBottomSheet(
                      status: "Starting",
                      startDate: '',
                    );
                  },
                );
              },
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_08),
              ),
              child: Text(
                "Shift Start",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
              ),
            ),
          );
        },
        loading: () => null,
        error: (error, stack) => null,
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
        height: 30,
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? const Color(0xFFEAF7F1)
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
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
                      height: 10,
                      width: 10,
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
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
          ],
        ),
      ),
    );
  }

//Leave Requst
  void _showLeaveRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,

      isScrollControlled: true,
      // isDismissible: false,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: const LeaveRequestBottomSheet(
            selectedLeaveType: '',
          ),
        );
      },
    );
  }

  /// Build Shift List Item
  Widget _buildShiftCard(
      AttendancesModel shiftList, int id, String date, String status, height) {
    return GestureDetector(
      onTap: () {
        if (status == "Ongoing") {
          ref.invalidate(selectedImageProvider);
          Utils.printLog("Ongoing Selected");
          showModalBottomSheet(
            context: context,
            backgroundColor: Constant.transparent,
            isScrollControlled: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Constant.CONTAINER_SIZE_20),
              ),
            ),
            builder: (BuildContext context) {
              return ShiftStartBottomSheet(status: "Ongoing", startDate: date);
            },
          );
        } else if (status == "Present") {
          Utils.printLog("Present Selected");
          showPersentBottomSheet(
              context, ref, id, shiftList.startDate, shiftList.endDate);
        } else {
          Utils.printLog("Else Selected");
          ref.invalidate(viewLeaveAndPendingListProvider);

          leaveBottomSheet(context, ref, shiftList, id, shiftList.startDate,
              shiftList.endDate, status);
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: height * 0.02),
        // padding: EdgeInsets.all(height * 0.02),
        padding: EdgeInsets.all(16),

        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  formatterDate(shiftList.startDate!),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                if (shiftList.endDate != null && shiftList.status == "Leave")
                  Text(
                    " - ${formatterDate(shiftList.endDate!)}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
              ],
            ),
            Text(
              status,
              style: AppStyles.customTextStyle(
                context,
                handleShift(status),
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void leaveBottomSheet(
      BuildContext context,
      WidgetRef ref,
      AttendancesModel shiftList,
      int id,
      String? startDate,
      String? endDate,
      status) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      builder: (context) {
        return ViewLeavePendingBottomSheet(
            shiftList: shiftList,
            id: id,
            startDate: startDate!,
            endDate: endDate!,
            status: status);
      },
    );
  }

  void showPersentBottomSheet(BuildContext context, WidgetRef ref, int id,
      String? startDate, String? endDate) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ViewShiftBottomSheet(
              id: id, startDate: startDate, endDate: endDate),
        );
      },
    );
  }

  String formatterDate(String date) {
    try {
      DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd/MM/yyyy").format(parsedDate);
    } catch (e) {
      Utils.printLog("Invalid date format: $date, Error: $e");
      return "Invalid Date";
    }
  }

  handleShift(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
        return const Color(0xFF268F5D);
      case "Pending":
        return const Color(0xFFFFC107);
      case "Approve":
        return const Color(0xFF268F5D);
      case "Leave":
        return const Color(0xFFF44336);
      case "Rejected":
        return const Color(0xFFF44336);
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }
}
