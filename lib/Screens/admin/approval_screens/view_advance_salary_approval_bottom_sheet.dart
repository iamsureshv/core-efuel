import 'package:efuelsoft/Screens/admin/approval_screens/advances_salary_rejection_bottom_sheet.dart';
import 'package:efuelsoft/model/advance_and_credit_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ViewAdvanceSalaryApprovalBottomSheet extends ConsumerStatefulWidget {
  const ViewAdvanceSalaryApprovalBottomSheet(
      {super.key, required this.requestData});

  // final int id;
  final AdvanceAndCreditListModel requestData;

  @override
  ViewAdvanceSalaryApprovalBottomSheetState createState() =>
      ViewAdvanceSalaryApprovalBottomSheetState();
}

class ViewAdvanceSalaryApprovalBottomSheetState
    extends ConsumerState<ViewAdvanceSalaryApprovalBottomSheet> {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Advance Salary",
                        // StringsUtil.CONFIRM_REJECTION,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Constant.SIZE_10),
                  Text(
                    "Advance Amount",
                    // StringsUtil.REMARKS_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_02),

                  Text(
                    widget.requestData.requestedAmount.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  // SizedBox(height: Constant.SIZE_10),
                  Text(
                    "Employee Name",
                    // StringsUtil.REMARKS_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_02),

                  Text(
                    widget.requestData.requestedByUser ?? "",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
//
                  // SizedBox(height: Constant.SIZE_10),
                  Text(
                    "Purpose of Advance",
                    // StringsUtil.REMARKS_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_02),

                  Text(
                    // "Medical Emergency",
                    widget.requestData.requestedPurpose ?? "",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const Divider(
                    color: Color(0xFFC6C6C6),
                    thickness: 0.5,
                  ),
                  // Text(
                  //   StringsUtil.CONFIRM_REJECTION_DES,
                  //   style: AppStyles.customTextStyle(
                  //     context,
                  //     Constant.BLACK_SECONDARY,
                  //     FontWeight.w400,
                  //     Constant.CONTAINER_SIZE_16,
                  //   ),
                  // ),
                  // SizedBox(height: Constant.CONTAINER_SIZE_10),
                  Text(
                    "Approve Amount",
                    // StringsUtil.REMARKS_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_08),
                  TextField(
                    controller: _remarksController,
                    maxLines: Constant.MAX_LINE_1,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      FilteringTextInputFormatter.deny(
                          StringsUtil.EMOJI_DENY_REGEX)
                    ],
                    keyboardType: TextInputType.number,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    decoration: InputDecoration(
                      hintText: StringsUtil.ENTER_TEXT,
                      hintStyle: AppStyles.customTextStyle(
                        context,
                        const Color(0xFFC6C6C6),
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                      labelStyle: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            NavUtil.onBackPressed(context);

                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                        Constant.CONTAINER_SIZE_16)),
                              ),
                              builder: (context) {
                                return AdvanceSalaryRejectionBottomSheet(
                                    id: 0, requestData: widget.requestData);
                              },
                            );
                            // }
                            // showRejectionBottomSheet(
                            //     context, widget.leave.leaveId);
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
                            if (_remarksController.text.trim().isEmpty) {
                              Utils.showToasts("Please fill approve amount",
                                  context, ToastGravity.CENTER);
                            } else {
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
                                    'selectedId':
                                        widget.requestData.requestedId,
                                    'userId': 21,
                                    'status': "true",
                                    'remarks': _remarksController.text,
                                    'approvedAmount': _remarksController.text,
                                  };

                                  Utils.printLog("Json Params $params");

                                  final responseData = await ref.read(
                                      approveAdvanceSalaryProvider(params)
                                          .future);

                                  if (responseData != null) {
                                    String? message =
                                        responseData.message?.isNotEmpty == true
                                            ? responseData.message
                                            : responseData.error;

                                    Utils.printLog("Final Message: $message");
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    Utils.showToasts(
                                        message!, context, ToastGravity.CENTER);

                                    ref.invalidate(
                                        getCreditAndSalaryApprovalListProvider);
                                    ref.invalidate(
                                        getAdvanceSalaryListProvider);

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

                  SizedBox(height: Constant.CONTAINER_SIZE_16),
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
}
