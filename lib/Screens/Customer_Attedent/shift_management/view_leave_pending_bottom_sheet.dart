import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/update_leave_request_bottom_sheet.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ViewLeavePendingBottomSheet extends ConsumerStatefulWidget {
  const ViewLeavePendingBottomSheet(
      {super.key,
      required this.id,
      required this.startDate,
      required this.endDate,
      required this.status,
      required this.shiftList});

  final int id;
  final String startDate;
  final String endDate;
  final String status;
  final AttendancesModel shiftList;
  @override
  _ViewLeavePendingBottomSheetState createState() =>
      _ViewLeavePendingBottomSheetState();
}

class _ViewLeavePendingBottomSheetState
    extends ConsumerState<ViewLeavePendingBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;
  bool _isLoading = false;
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
      'userId':loginUserId,
      'startDate': widget.startDate.toString(),
      'endDate': widget.endDate.toString(),
      'status': widget.status,
    });
    Utils.printLog("Params : $params");
    final shiftListAsync = ref.watch(viewLeaveAndPendingListProvider(params));

    return Stack(
      children: [
        Container(
          child: shiftListAsync.when(
            data: (shiftList) {
              if (shiftList.isEmpty) {
                return const SizedBox(
                    height: 350,
                    child: Center(child: Text("No shift data available")));
              }

              final shift = shiftList.first;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Stack(
                  children: [
                    Container(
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
                                child: Text("${shift.status}  ",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        const Color(0xFF000000),
                                        FontWeight.w600,
                                        20)),
                              ),
                              if (widget.status == "Pending")
                                GestureDetector(
                                  onTap: () async {
                                    await Utils.showCustomDialogueBox(
                                        context: context,
                                        title: "Confirm Deletion",
                                        message:
                                            "Are you sure you want to delete this leave request? This action cannot be undone.?",
                                        onConfirm: () async {
                                          final networkConnected = await ref
                                              .read(networkProvider.notifier)
                                              .isNetworkAvailable();

                                          if (!networkConnected) {
                                            Utils.printLog(
                                                StringsUtil.NO_CONNECTION_TEXT);
                                            return;
                                          } else {
                                            try {
                                              setState(() {
                                                _isLoading = true;
                                              });
                                              final params = {
                                                'selectedId':
                                                    shift.leaveId.toString(),
                                                'userId': loginUserId,
                                              };
                                              Utils.printLog(
                                                  "Json Params $params");

                                              final responseData = await ref
                                                  .read(deleteShiftProvider(
                                                          params)
                                                      .future);

                                              if (responseData != null) {
                                                String? message = responseData
                                                            .message
                                                            ?.isNotEmpty ==
                                                        true
                                                    ? responseData.message
                                                    : responseData.error;

                                                Utils.printLog(
                                                    "Final Message: $message");

                                                if (message != null &&
                                                    message.isNotEmpty) {
                                                  WidgetsBinding.instance
                                                      .addPostFrameCallback(
                                                          (_) {
                                                    Utils.showToasts(
                                                        message,
                                                        context,
                                                        ToastGravity.CENTER);
                                                  });
                                                }

                                                ref.invalidate(
                                                    getShiftLitProvider);

                                                if (mounted) {
                                                  setState(() {
                                                    _isLoading = false;
                                                  });
                                                }

                                                // ignore: use_build_context_synchronously
                                                NavUtil.onBackPressed(context);
                                              } else {
                                                setState(() {
                                                  _isLoading = false;
                                                });
                                              }
                                            } catch (e) {
                                              setState(() {
                                                _isLoading = false;
                                              });
                                              Utils.printLog(
                                                  'Error in Deletion button onPressed: $e');
                                            }
                                          }
                                        });
                                  },
                                  child: SvgPicture.asset(
                                      ImageAndSvgUtils.TRASH_BIN_SVG,
                                      color: Constant.RED_PRIMARY),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Half-Day Radio Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text("Leave Type",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        const Color(0xFF666666),
                                        FontWeight.w400,
                                        14)),
                              ),
                              const Text(":"),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: Text(parseLeaveType(shift.type) ?? "",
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

                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("From",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF666666),
                                      FontWeight.w400,
                                      14)),
                              Text(shift.startTime ?? "",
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
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("To",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF666666),
                                      FontWeight.w400,
                                      14)),
                              Text(shift.endTime ?? "",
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

                          const SizedBox(height: 8),

                          Text("Purpose of Leave",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF666666),
                                  FontWeight.w400,
                                  14)),
                          const SizedBox(height: 10),

                          Text(shift.purpose ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  FontWeight.w500,
                                  16)),
                          // Date Picker
                          // _buildDateField("Date"),
                          const SizedBox(height: 20),
                          if (widget.status == "Pending")
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  NavUtil.onBackPressed(context);
                                  // Show
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    isScrollControlled: true,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20)),
                                    ),
                                    builder: (BuildContext context) {
                                      return UpdateLeaveRequestBottomSheet(
                                          selectedLeaveType:
                                              parseLeaveType(shift.type!),
                                          shiftList: shift);
                                    },
                                  );
                                },
                                style: AppStyles.outlineButtonStyle(),
                                icon:
                                    SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
                                label: Text(
                                  'Edit',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF268F5D),
                                      FontWeight.w500,
                                      16),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_isLoading)
                      SizedBox(
                          height: 350, child: Center(child: ColorLoader3())),
                    Positioned(
                      top: -50,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {});
                          Navigator.pop(context);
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
          ),
        ),
      ],
    );
  }
}

parseLeaveType(value) {
  if (value == 'HALF_DAY') {
    return 'Half a Day';
  } else {
    return 'Full day';
  }
}
