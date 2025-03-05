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

class RejectedPendingApprovalBottomSheet extends ConsumerStatefulWidget {
  const RejectedPendingApprovalBottomSheet({super.key, required this.id});

  final int id;

  @override
  _RejectedPendingApprovalBottomSheetState createState() =>
      _RejectedPendingApprovalBottomSheetState();
}

class _RejectedPendingApprovalBottomSheetState
    extends ConsumerState<RejectedPendingApprovalBottomSheet> {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Confirm Rejection?",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Are you sure want to reject the request? This action cannot be undone.",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    // style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Remarks",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _remarksController,
                    maxLines: 3,
                    maxLength: 200,
                    decoration: InputDecoration(
                      hintText: "Enter Text",
                      hintStyle: AppStyles.placeholder(context),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            NavUtil.onBackPressed(context);
                          },
                          style: AppStyles.outlineButtonStyle(),
                          child: Text(
                            'Cancel',
                            style: AppStyles.customTextStyle(context,
                                Constant.GREEN_PRIMARY, FontWeight.w500, 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF44336),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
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
                                    'userId': NetworkUrl.USER_ID,
                                    'status': "false",
                                    'remarks': _remarksController.text
                                  };
                                  Utils.printLog("Json Params $params");

                                  final responseData = await ref.read(
                                      approveAndLeaveProvider(params).future);

                                  if (responseData != null) {
                                    Utils.showToasts(responseData.message!,
                                        context, ToastGravity.CENTER);
                                    setState(() {
                                      _isLoading = false;
                                    });

                                    // Utils.showToasts(responseData.message!,context,FL);
                                    ref.invalidate(getApprovalListProvider);

                                    ref.invalidate(getShiftLitProvider);
                                    // ignore: use_build_context_synchronously
                                    NavUtil.onBackPressed(context);

                                    // Utils.printLog(
                                    //     "Success Deleted ${responseData['message']}");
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
                          child: Text("Reject",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.WHITE_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
}
