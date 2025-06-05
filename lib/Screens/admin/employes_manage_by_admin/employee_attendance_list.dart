import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_shift_details_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/add_employe_screen.dart';
import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/model/employee_attendance_model.dart';
import 'package:efuelsoft/model/employee_list_model.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class EmployeeAttendanceListScreen extends ConsumerStatefulWidget {
  const EmployeeAttendanceListScreen({super.key, required this.employeeDetail});
  final EmployeeList employeeDetail;
  @override
  _EmployeeAttendanceListState createState() => _EmployeeAttendanceListState();
}

class _EmployeeAttendanceListState
    extends ConsumerState<EmployeeAttendanceListScreen> {
  final _dateController = TextEditingController();
  bool _isLoading = false;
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
      'userId': employeeId,
      'partUrl': NetworkUrl.employeeAttendanceUrl,
    });

    final employeeAttendanceList =
        ref.watch(getEmployeeAttendanceProvider(param2));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Center(
          child: Text(
            "Attendance Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        leading: const IconButton(
          icon: SizedBox.shrink(),
          onPressed: null,
        ),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                              FontWeight.w700,
                              Constant.CONTAINER_SIZE_24,
                            ),
                          ),

                          Text(
                            date,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_18,
                            ),
                          ),
                          SizedBox(height: Constant.CONTAINER_SIZE_10),

                          // SizedBox(height: height * 0.02),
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
                              SizedBox(width: Constant.CONTAINER_SIZE_10),
                              Expanded(
                                child: Container(
                                  height: Constant.CONTAINER_SIZE_40,
                                  margin: EdgeInsets.only(
                                      bottom: Constant.CONTAINER_SIZE_10),
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Status",
                                    items: ListUtil.shiftStatus,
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
                        final docList = data.attendanceList;

                        if (docList == null || docList.isEmpty) {
                          return Center(
                            child: Text(
                              "No attendance data available.",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: docList.length,
                          itemBuilder: (context, index) =>
                              _buildEmployeeCard(docList[index]),
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (err, _) => Center(
                        child: Text(
                          "$err",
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
                ],
              ),
            ),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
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

  Widget _buildEmployeeCard(AttendanceList employee) {
    final name = employee.date ?? '';
    final startDate = employee.startDate ?? '';
    final endDate = employee.endDate ?? '';
    final shiftStatus = employee.status ?? '';
    final id = employee.id ?? 0;

    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(
          name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          startDate,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        onTap: () {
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
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                color: shiftStatus != 'OffShift'
                    ? Constant.TINT_COLOR
                    : Constant.WHITE_SECONDARY_2,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                shiftStatus,
                style: AppStyles.customTextStyle(
                  context,
                  shiftStatus != 'OffShift'
                      ? Constant.WHITE_PRIMARY
                      : Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_12,
                ),
              ),
            ),
            const SizedBox(width: 15),
            SvgPicture.asset(
              ImageAndSvgUtils.ARROW_FORWARD_IOS,
              height: 14,
              width: 14,
              color: Constant.BLACK_SECONDARY,
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}
