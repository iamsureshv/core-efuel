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
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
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
  const OnShiftScreen({super.key});

  @override
  ShiftDateTimePageState createState() => ShiftDateTimePageState();
}

class ShiftDateTimePageState extends ConsumerState<OnShiftScreen> {
  String? selectedMonth;
  String? selectedStatus;
  DateTime? selectedDate;
  List<String> statusList = [];
  static final Location _location = Location();
  static LocationData? _locationData;

  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await fetchLoginUserDetails();
    await loadStatus();
  }

  Future<void> fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) setState(() {});
  }

  Future<void> loadStatus() async {
    final jsonString =
        await rootBundle.loadString('assets/stub_data/shift_status.json');
    final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
    statusList = List<String>.from(jsonData["shift_status"]);
    if (mounted) setState(() {});
  }

  Future<void> getLocationData() async {
    try {
      await Utils.checkLocationService(context);
      _locationData = await _location.getLocation();
      if (_locationData != null) {
        ref.read(latitudeProvider.notifier).state = _locationData!.latitude!;
        ref.read(longitudeProvider.notifier).state = _locationData!.longitude!;
      }
    } catch (e) {
      Utils.printLog("Error fetching location data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final shiftListAsync =
        ref.watch(getShiftLitProvider(jsonEncode({'id': loginUserId})));
    final isLoading = ref.watch(loadingProvider);
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: _buildAppBar(context),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          _buildMainContent(context, height, shiftListAsync),
          if (isLoading) Center(child: ColorLoader3()),
        ],
      ),
      floatingActionButton: _buildFAB(shiftListAsync, width),
    );
  }

  AppBar _buildAppBar(BuildContext context) => AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text("Shift",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w600, Constant.CONTAINER_SIZE_20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
      );

  Widget _buildMainContent(BuildContext context, double height,
          AsyncValue<List<AttendancesModel>> shiftListAsync) =>
      Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            SizedBox(height: height * 0.02),
            _buildFilters(context),
            SizedBox(height: height * 0.01),
            _buildShiftList(context, shiftListAsync),
          ],
        ),
      );

  Widget _buildHeader(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "Shift Date",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_700,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
          ),
          GestureDetector(
            onTap: _showLeaveRequestBottomSheet,
            child: Text(
              "Leave Request",
              style: AppStyles.customUnderLinedTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ],
      );

  Widget _buildFilters(BuildContext context) => Row(
        children: [
          Expanded(
            child: Container(
              height: Constant.CONTAINER_SIZE_40,
              margin: EdgeInsets.only(bottom: Constant.SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "Select Month",
                items: ListUtil.monthList,
                selectedValue: selectedMonth,
                selectedFilter: selectedMonth != null ? true : false,
                onItemSelected: (value) {
                  Utils.printLog("Selected Month $value");
                  ref.read(selectedFilterProvider.notifier).state = value;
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
              margin: EdgeInsets.only(bottom: Constant.SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "Status",
                items: statusList,
                selectedValue: selectedStatus,
                selectedFilter: selectedStatus != null ? true : false,
                onItemSelected: (value) {
                  Utils.printLog("Selected Status $value");
                  ref.read(selectedStatusProvider.notifier).state = value;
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
      );
  Widget _buildShiftList(BuildContext context,
          AsyncValue<List<AttendancesModel>> shiftListAsync) =>
      Expanded(
        child: shiftListAsync.when(
          data: (shiftList) {
            if (shiftList.isEmpty) return _noData(context);

            // ✅ Apply month and status filters
            final filteredList = shiftList.where((shift) {
              final matchesMonth = selectedMonth == null ||
                  Utils.toMonthYear(shift.startDate!) == selectedMonth;
              final matchesStatus =
                  selectedStatus == null || shift.status == selectedStatus;
              return matchesMonth && matchesStatus;
            }).toList();

            if (filteredList.isEmpty) return _noData(context);

            final groupedShifts = _groupShiftsByMonth(filteredList);
            final sortedKeys = groupedShifts.keys.toList()
              ..sort((a, b) => DateFormat("MMMM-yyyy")
                  .parse(b)
                  .compareTo(DateFormat("MMMM-yyyy").parse(a)));

            return ListView.builder(
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                final monthYear = sortedKeys[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMonthHeader(context, monthYear),
                    ...groupedShifts[monthYear]!
                        .map((shift) => _buildShiftCard(context, shift))
                        .toList(),
                  ],
                );
              },
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (e, _) => Center(
            child: Text(
              "$e",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      );

  Map<String, List<AttendancesModel>> _groupShiftsByMonth(
      List<AttendancesModel> shiftList) {
    final grouped = <String, List<AttendancesModel>>{};
    for (final shift in shiftList) {
      final dateTime = DateFormat("dd-MM-yyyy HH:mm").parse(shift.startDate!);
      final monthYear = DateFormat("MMMM-yyyy").format(dateTime);
      grouped.putIfAbsent(monthYear, () => []).add(shift);
    }
    return grouped;
  }

  Widget _buildMonthHeader(BuildContext context, String monthYear) => Container(
        width: double.infinity,
        decoration: AppStyles.listCardHeaderContainerDecoration(context),
        margin: EdgeInsets.only(bottom: Constant.SIZE_10),
        padding: EdgeInsets.all(Constant.SIZE_10),
        child: Text(
          monthYear,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      );

  Widget _noData(BuildContext context) => Center(
        child: Text(
          "No shifts available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      );

  Widget _buildFAB(
      AsyncValue<List<AttendancesModel>> shiftListAsync, double width) {
    return shiftListAsync.when(
      data: (shiftList) {
        final hasOngoingShift = shiftList.any((s) => s.status == "Ongoing");
        if (hasOngoingShift) return const SizedBox.shrink();
        return SizedBox(
          height: Constant.CONTAINER_SIZE_40,
          child: FloatingActionButton.extended(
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
                builder: (context) => const ShiftStartBottomSheet(
                  status: "Starting",
                  startDate: '',
                ),
              );
            },
            label: Text(
              "Shift Start",
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
            backgroundColor: Constant.GREEN_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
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

  void _showLeaveRequestBottomSheet() => Utils.showAnimatedBottomDialog(
        context: context,
        header: "Leave Request",
        child:
            const LeaveRequestBottomSheet(selectedLeaveType: '', isEdit: false),
      );

  Widget _buildShiftCard(BuildContext context, AttendancesModel shift) {
    final statusColor = _handleShiftColor(shift.status!);
    return GestureDetector(
      onTap: () => _handleShiftTap(shift),
      child: Container(
        margin: EdgeInsets.only(bottom: Constant.SIZE_10),
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      Utils.toSlashDateFormat(shift.startDate!),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                    if (shift.status! == "Leave" &&
                        Utils.toSlashDateFormat(shift.startDate!) !=
                            Utils.toSlashDateFormat(shift.endDate!)) ...[
                      Text(
                        " - ",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                      Text(
                        Utils.toSlashDateFormat(shift.endDate!),
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ],
                  ],
                ),
                if (shift.status == "Pending")
                  Text(
                      shift.status! == "Pending"
                          ? "Admin hasn’t approved yet"
                          : shift.status! == "Rejected"
                              ? "Admin rejected the leave request"
                              : "",
                      style: AppStyles.customTextStyle(
                          context,
                          shift.status! == "Pending"
                              ? Constant.BLACK_PRIMARY
                              : statusColor,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14)),
              ],
            ),
            Text(
              shift.status! == "Pending"
                  ? "Requested for leave"
                  : shift.status!,
              style: AppStyles.customTextStyle(
                context,
                statusColor,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleShiftTap(AttendancesModel shift) {
    switch (shift.status) {
      case "Ongoing":
        ref.invalidate(selectedImageProvider);
        showModalBottomSheet(
          context: context,
          backgroundColor: Constant.transparent,
          isScrollControlled: true,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_20))),
          builder: (context) => ShiftStartBottomSheet(
              status: "Ongoing", startDate: shift.startDate!),
        );
        break;
      case "Present":
        ref.invalidate(viewShiftListProvider);

        Utils.showAnimatedBottomDialog(
          context: context,
          header: "Present",
          child: ViewShiftBottomSheet(
              id: shift.id!,
              startDate: shift.startDate,
              endDate: shift.endDate),
        );

        break;
      default:
        ref.invalidate(viewLeaveAndPendingListProvider);

        Utils.showAnimatedBottomDialog(
          context: context,
          header: "Leave Request",
          child: ViewLeavePendingBottomSheet(
            shiftList: shift,
            id: shift.id!,
            startDate: shift.startDate!,
            endDate: shift.endDate!,
            status: shift.status!,
          ),
        );
    }
  }

  Color _handleShiftColor(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
      case "Approve":
        return const Color(0xFF268F5D);
      case "Pending":
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      case "Leave":
      case "Rejected":
        return const Color(0xFFF44336);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }
}
