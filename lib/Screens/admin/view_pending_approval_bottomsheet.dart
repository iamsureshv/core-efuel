import 'package:efuelsoft/Screens/admin/rejected_leave_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ViewPendingApprovalBottomSheet extends ConsumerStatefulWidget {
  const ViewPendingApprovalBottomSheet({super.key, required this.leave});

  final leave;

  @override
  _ViewPendingApprovalBottomSheetState createState() =>
      _ViewPendingApprovalBottomSheetState();
}

class _ViewPendingApprovalBottomSheetState
    extends ConsumerState<ViewPendingApprovalBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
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
                  Text(
                    "Leave Request",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Employee Name",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.employeeName ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Employee Type",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.role ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Leave Type",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.type,
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("From",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.startTime ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("To",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.endTime ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Purpose of Leave",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF666666), FontWeight.w400, 14)),
                      Text(widget.leave.purpose ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
                  // const Divider(
                  //   color: Color(0xFFC6C6C6),
                  //   thickness: 0.5,
                  // ),
                  const SizedBox(
                    height: 15,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            NavUtil.onBackPressed(context);

                            showRejectionBottomSheet(
                                context, widget.leave.leaveId);
                          },
                          style: AppStyles.errorOutlineButtonStyle(),
                          child: Text(
                            'Reject',
                            style: AppStyles.customTextStyle(
                                context, Constant.red, FontWeight.w500, 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.GREEN_PRIMARY,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            setState(() {
                              _isLoading = true;
                            });
                            final networkConnected = await ref
                                .read(networkProvider.notifier)
                                .isNetworkAvailable();

                            if (!networkConnected) {
                              Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                              return;
                            } else {
                              try {
                                final params = {
                                  'selectedId': widget.leave.leaveId,
                                  'userId': NetworkUrl.USER_ID,
                                  'status': "true",
                                  'remarks': ""
                                };

                                Utils.printLog("Json Params $params");

                                final responseData = await ref.read(
                                    approveAndLeaveProvider(params).future);

                                if (responseData != null) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                  Utils.showToasts(responseData.message!,
                                      context, ToastGravity.CENTER);
                                  // Utils.showToast(responseData.message!);
                                  ref.invalidate(getApprovalListProvider);
                                  ref.invalidate(getShiftLitProvider);

                                  // ignore: use_build_context_synchronously
                                  NavUtil.onBackPressed(context);

                                  Utils.printLog(
                                      "Success Approved ${responseData}");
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
                          },
                          child: Text("Approve",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.WHITE_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            SizedBox(height: 350, child: Center(child: ColorLoader3())),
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
  }

  showRejectionBottomSheet(BuildContext context, int id) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return RejectedPendingApprovalBottomSheet(id: id);
      },
    );
  }
}
