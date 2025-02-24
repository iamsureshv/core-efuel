import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:efuelsoft/Screens/Customer_Attedent.dart/shift_management/leave_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent.dart/shift_management/shift_start_and_end_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent.dart/shift_management/view_shift_details_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';

class OnShiftScreen extends ConsumerStatefulWidget {
  @override
  _ShiftDateTimePageState createState() => _ShiftDateTimePageState();
}

class _ShiftDateTimePageState extends ConsumerState<OnShiftScreen> {
  @override
  void initState() {
    // TODO: implement initState
    Future.microtask(() => ref.refresh(getShiftLitProvider("")));
    getLocationData();
    super.initState();
  }

  static final Location _location = Location();
  static LocationData? _locationData;

  Future<void> getLocationData() async {
    try {
      await Utils.checkLocationService(context);
      _locationData = await _location.getLocation();
      double latitude = _locationData!.latitude!;
      double longitude = _locationData!.longitude!;
      Utils.printLog("locationData  :::::::::: ${_locationData}");
      print(
          "Location data fetched: $_locationData      ${_locationData!.latitude!}  ${_locationData!.longitude!}");
      setState(() {
        ref.read(latitudeProvider.notifier).state = latitude;
        ref.read(longitudeProvider.notifier).state = longitude;
      });
    } catch (e) {
      print("Error fetching location data: $e");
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

  final List<String> statusList = [
    "Present",
    "Leave",
    "Requested for leave",
  ];

  String selectedMonth = "October";
  String? selectedStatus;

  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    final shiftListAsync = ref.watch(getShiftLitProvider(""));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: const Color(0xFFF9F9F9),
        title: Text(
          "Shift",
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF333333),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                        const Color(0xFF333333),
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
                          style: AppStyles.customTextStyle(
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
              // Dropdowns for Month and Status
              Row(
                children: [
                  Expanded(
                      child: _buildDropdown("Month", months, selectedMonth,
                          (value) {
                    ref.read(selectedFilterProvider.notifier).state =
                        value ?? "";
                    setState(() {
                      selectedMonth = value!;
                    });
                  })),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildDropdown(
                          "Status", statusList, selectedStatus, (value) {
                    ref.read(selectedStatusProvider.notifier).state =
                        value ?? "";
                    setState(() {
                      selectedStatus = value;
                    });
                  })),
                ],
              ),

              SizedBox(height: height * 0.025),

              // Shift List
              Expanded(
                child: shiftListAsync.when(
                  data: (shiftList) => ListView.builder(
                    itemCount: shiftList.length,
                    itemBuilder: (context, index) {
                      final shift = shiftList[index];
                      return _buildShiftCard(
                          shift.id!, shift.startDate!, shift.status!, height);
                    },
                  ),
                  loading: () => Center(child: ColorLoader3()),
                  error: (error, stack) => Center(
                      child: Text(
                    "$error",
                    style: AppStyles.customTextStyle(
                      context,
                      const Color(0xFF333333),
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  )),
                ),
              ),
            ],
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButton: SizedBox(
        width: width / 3.5,
        height: 45,
        child: FloatingActionButton(
            onPressed: () {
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
                  return const ShiftStartBottomSheet();
                },
              );
            },
            backgroundColor: Constant.GREEN_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
            ),
            child: Text("Shift Start",
                style: AppStyles.customTextStyle(context, Constant.white,
                    Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14))),
      ),
    );
  }

//Leave Requst
  void _showLeaveRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return const LeaveRequestBottomSheet();
      },
    );
  }

  /// Build Dropdown
  Widget _buildDropdown(String hint, List<String> items, String? selectedValue,
      Function(String?) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          value: selectedValue, // Allow null values
          hint: Text(
            hint,
            style: AppStyles.customTextStyle(
              context,
              const Color(0xFF333333),
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: AppStyles.customTextStyle(
                  context,
                  const Color(0xFF333333),
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          buttonStyleData: const ButtonStyleData(
              height: 42, padding: EdgeInsets.symmetric(horizontal: 5)),
          iconStyleData: const IconStyleData(
              icon: Icon(Icons.arrow_drop_down, size: 24, color: Colors.black)),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 250,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }

  /// Build Shift List Item
  Widget _buildShiftCard(int id, String date, String status, height) {
    return GestureDetector(
      onTap: () {
        if (status == "Ongoing") {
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
              return const ShiftStartBottomSheet();
            },
          );
          // showBottomSheet(context, ref, id);
        } else if (status == "Present") {
          Utils.printLog("Present Selected");
          showBottomSheet(context, ref, id);
        } else {
          Utils.printLog("Else Selected");
          showRequestedLeaveBottomSheet(context, ref, id);
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: height * 0.02),
        padding: EdgeInsets.all(height * 0.02),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              formatterDate(date),
              style: AppStyles.textStyle(context),
            ),
            Text(
              status,
              style: AppStyles.customTextStyle(
                context,
                handleShift(status),
                // const Color(0xFF333333),
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showRequestedLeaveBottomSheet(
      BuildContext context, WidgetRef ref, int id) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final shiftListAsync =
                ref.watch(viewShiftListProvider(id.toString()));

            return shiftListAsync.when(
              data: (shiftList) {
                if (shiftList.isEmpty) {
                  return const Center(child: Text("No shift data available"));
                }

                final shift = shiftList.first;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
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
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF000000),
                                      FontWeight.w600,
                                      20)),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final networkConnected = await ref
                                    .read(networkProvider.notifier)
                                    .isNetworkAvailable();

                                if (!networkConnected) {
                                  Utils.printLog(
                                      StringsUtil.NO_CONNECTION_TEXT);
                                  return;
                                } else {
                                  try {
                                    final params = {
                                      'selectedId': shift.shiftId.toString(),
                                      // 'endPointName': NetworkUrl
                                      //     .removeTreatingDoctorEndPoint,
                                      // "request_type": NetworkUrl.postRequestURL,
                                      // "source": NetworkUrl.sourceURL
                                    };
                                    Utils.printLog("Json Params $params");

                                    final responseData = await ref.read(
                                        deleteShiftProvider(params).future);

                                    if (responseData != null) {
                                      Utils.printLog("Success Deleted");
                                    } else {
                                      setState(() {
                                        // _isLoading = false;
                                      });
                                    }
                                  } catch (e) {
                                    setState(() {
                                      // _isLoading = false;
                                    });
                                    Utils.printLog(
                                        'Error in Deletion button onPressed: $e');
                                  }
                                }
                              },
                              child: Text("Delete Photo",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.GREEN_PRIMARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                  textAlign: TextAlign.end),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Half-Day Radio Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Date",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftStartTime ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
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
                            Text("Time",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftStartTime ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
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
                            Text("Day",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftStartDay ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
                          ],
                        ),
                        // Date Picker
                        // _buildDateField("Date"),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text("Shift End",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF000000),
                                      FontWeight.w600,
                                      20)),
                            ),
                            GestureDetector(
                              onTap: () {
                                // WidgetsBinding.instance
                                //     .addPostFrameCallback((_) {
                                //   if (shift.shiftEndSelfie != null &&
                                //       shift.shiftEndSelfie!.isNotEmpty) {
                                // showImagePopup(context, shift.shiftEndSelfie!);
                                //   }
                                // });
                                // showImagePopup(context, shift.shiftStartSelfie);
                              },
                              child: Text("View Photo",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.GREEN_PRIMARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                  textAlign: TextAlign.end),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        // Half-Day Radio Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Date",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftEndTime ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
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
                            Text("Time",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftEndTime ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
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
                            Text("Day",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(shift.shiftEndDay ?? "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF000000),
                                    FontWeight.w500,
                                    16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: const Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Center(child: Text("Error: $error")),
              ),
            );
          },
        );
      },
    );
  }

  void showBottomSheet(BuildContext context, WidgetRef ref, int id) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      builder: (context) {
        return ViewShiftBottomSheet(id: id);
      },
    );
  }

  String formatterDate(String date) {
    try {
      DateTime parsedDate = DateTime.parse(date).toLocal();
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      Utils.printLog("Invalid date format: $date, Error: $e");
      return "Invalid Date";
    }
  }

  handleShift(String status) {
    switch (status) {
      case "Ongoing":
        return const Color(0xFF333333);
      case "Present":
        return const Color(0xFF268F5D);
      case "Leave":
        return const Color(0xFFF44336);
      case "Requested For Leave":
        return Constant.orange;
      default:
        return const Color(0xFF333333);
    }
  }
}
