import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RejectedApprovalBottomSheet extends ConsumerStatefulWidget {
  const RejectedApprovalBottomSheet(
      {super.key, required this.id, required this.requestData});

  final int id;
  final List<Map<String, dynamic>> requestData;

  @override
  _RejectedPendingApprovalBottomSheetState createState() =>
      _RejectedPendingApprovalBottomSheetState();
}

class _RejectedPendingApprovalBottomSheetState
    extends ConsumerState<RejectedApprovalBottomSheet> {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        StringsUtil.CONFIRM_REJECTION,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Constant.SIZE_08),
                  Text(
                    StringsUtil.CONFIRM_REJECTION_DES,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  Text(
                    StringsUtil.REMARKS_TEXT,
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
                    maxLines: Constant.MAX_LINE_3,
                    maxLength: 200,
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
                          },
                          style: AppStyles.outlineButtonStyle(),
                          child: Text(
                            StringsUtil.CANCEL_TEXT,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.RED_PRIMARY,
                            minimumSize: Size(
                                double.infinity, Constant.CONTAINER_SIZE_50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
                            ),
                          ),
                          onPressed: () async {
                            if (_remarksController.text.isNotEmpty) {
                              final networkConnected = await ref
                                  .read(networkProvider.notifier)
                                  .isNetworkAvailable();

                              setState(() {
                                _isLoading = true;
                              });
                              if (!networkConnected) {
                                Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                                return;
                              } else {
                                try {
                                  final params = {
                                    'selectedId': widget.id,
                                    'request': widget.requestData,
                                    'userId': loginUserId,
                                    'status': "false",
                                    'remarks': _remarksController.text
                                  };
                                  Utils.printLog("Json Params $params");

                                  final responseData = await ref.read(
                                      rejectApprovalProvider(params).future);

                                  if (responseData != null) {
                                    Utils.showToasts(responseData.message!,
                                        context, ToastGravity.CENTER);
                                    setState(() {
                                      _isLoading = false;
                                    });

                                    ref.invalidate(getApprovalListProvider);
                                    ref.invalidate(
                                        getCreditApprovalListProvider);
                                    ref.invalidate(
                                        getCreditAndSalaryApprovalListProvider);

                                    // ignore: use_build_context_synchronously
                                    NavUtil.onBackPressed(context);
                                    NavUtil.navigateToWithReplacement(
                                        // ignore: use_build_context_synchronously
                                        context,
                                        AdminApprovalScreen());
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
                            } else {
                              Utils.showToast("Please enter remarks");
                            }
                          },
                          child: Text(StringsUtil.REJECT,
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
