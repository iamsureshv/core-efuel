import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/update_leave_request_bottom_sheet.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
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
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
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
                                    await showCustomDialogueBox(context,
                                        () async {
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
                                            'userId': "1",
                                            //  shift.leaveId.toString(),
                                          };
                                          Utils.printLog("Json Params $params");

                                          final responseData = await ref.read(
                                              deleteShiftProvider(params)
                                                  .future);

                                          if (responseData != null) {
                                            String? message = responseData
                                                        .message?.isNotEmpty ==
                                                    true
                                                ? responseData.message
                                                : responseData.error;

                                            Utils.printLog(
                                                "Final Message: $message");

                                            if (message != null &&
                                                message.isNotEmpty) {
                                              WidgetsBinding.instance
                                                  .addPostFrameCallback((_) {
                                                Utils.showToasts(
                                                    message,
                                                    context,
                                                    ToastGravity.CENTER);
                                              });
                                            }

                                            ref.invalidate(getShiftLitProvider);

                                            if (mounted) {
                                              setState(() {
                                                _isLoading = false;
                                              });
                                            }

                                            // ignore: use_build_context_synchronously
                                            NavUtil.onBackPressed(context);

                                            // if (responseData != null) {
                                            //   Utils.showToasts(message, context,
                                            //       ToastGravity.CENTER);
                                            //   // });
                                            //   // Utils.showToast(
                                            //   //     responseData.message!);
                                            //   ref.invalidate(getShiftLitProvider);

                                            //   // ignore: use_build_context_synchronously
                                            //   NavUtil.onBackPressed(context);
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
                              Text("Leave Type",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF666666),
                                      FontWeight.w400,
                                      14)),
                              Text(parseLeaveType(shift.type) ?? "",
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
                          setState(() {
                            // _fromDateController.clear();
                            // _toDateController.clear();
                            // _purposeController.clear();
                            // selectedLeaveType = '';
                          });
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

Future<void> showCustomDialogueBox(
  BuildContext context,
  VoidCallback onConfirm, // Accept callback function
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                color: Constant.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Text(
                        "Confirm Leave Cancellation?",
                        style: AppStyles.customTextStyle(context,
                            Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    Text(
                      "Are you sure you want to cancel your leave?",
                      style: AppStyles.customTextStyle(context,
                          const Color(0xFF666666), FontWeight.w400, 16),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            // width: 200,
                            child: OutlinedButton(
                              onPressed: () {
                                NavUtil.onBackPressed(context);
                              },
                              style: AppStyles.outlineButtonStyle(),
                              child: Text(
                                'No',
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF268F5D),
                                    FontWeight.w500,
                                    16),
                                // style: AppStyles.subHeadingBlueStyle()
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20.0),
                        Expanded(
                          child: SizedBox(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context); // Close the dialog
                                onConfirm(); // Execute callback function
                              },
                              style: AppStyles.alertBoxButtonStyle(),
                              child: Text(
                                'Yes',
                                style: AppStyles.customTextStyle(context,
                                    Constant.WHITE_PRIMARY, FontWeight.w500, 16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: -3,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

parseLeaveType(value) {
  if (value == 'HALF_DAY') {
    return 'Half a Day';
  } else {
    return 'Full day';
  }
}

  // Show the second bottom sheet for Half a Day selection
  
