import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/rejected_leave_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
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
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_20)),
              color: Constant.WHITE_PRIMARY,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: Constant.CONTAINER_SIZE_50,
                      height: Constant.SIZE_05,
                      decoration: BoxDecoration(
                        color: Constant.BLACK_SECONDARY,
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                      ),
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  Text(
                    "Leave Request",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  SizedBox(
                    height: Constant.SIZE_05,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.EMPLOYEE_NAME,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.employeeName ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  const DividerWidget(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.EMPLOYEE_TYPE,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF666666),
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.role ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.LEAVE_TYPE,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF666666),
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.type,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.FROM,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF666666),
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.startTime ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.TO,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF666666),
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.endTime ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(StringsUtil.PURPOSE_OF_LEAVE,
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF666666),
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14)),
                      Text(widget.leave.purpose ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF000000),
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ],
                  ),
                  SizedBox(
                    height: Constant.CONTAINER_SIZE_15,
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
                            StringsUtil.REJECT,
                            style: AppStyles.customTextStyle(context,
                                Constant.RED_PRIMARY, FontWeight.w500, 16),
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.GREEN_PRIMARY,
                            minimumSize: Size(
                                double.infinity, Constant.CONTAINER_SIZE_50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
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
                                  'userId': loginUserId,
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
                                  ref.invalidate(getApprovalListProvider);
                                  ref.invalidate(getShiftLitProvider);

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
                          child: Text(StringsUtil.APPROVED_TEXT,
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
            top: -Constant.CONTAINER_SIZE_50,
            right: Constant.CONTAINER_SIZE_12,
            child: GestureDetector(
              onTap: () {
                setState(() {});
                Navigator.pop(context);
              },
              child: Container(
                padding: EdgeInsets.all(Constant.SIZE_08),
                decoration: BoxDecoration(
                  color: Constant.WHITE_PRIMARY,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Constant.BLACK_PRIMARY,
                      blurRadius: Constant.SIZE_05,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.close,
                  size: Constant.CONTAINER_SIZE_24,
                  color: Constant.BLACK_PRIMARY,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_16)),
      ),
      builder: (context) {
        return RejectedPendingApprovalBottomSheet(id: id);
      },
    );
  }
}
