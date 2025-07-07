import 'package:efuelsoft/common/app_imports.dart';

class RejectedPendingApprovalBottomSheet extends ConsumerStatefulWidget {
  const RejectedPendingApprovalBottomSheet({super.key, required this.id});
  final int id;

  @override
  ConsumerState<RejectedPendingApprovalBottomSheet> createState() =>
      _RejectedPendingApprovalBottomSheetState();
}

class _RejectedPendingApprovalBottomSheetState
    extends ConsumerState<RejectedPendingApprovalBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  int loginUserId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() => loginUserId = userId);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Constant.CONTAINER_SIZE_20),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  SizedBox(height: Constant.SIZE_08),
                  _buildDescription(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildRemarksLabel(context),
                  SizedBox(height: Constant.SIZE_08),
                  _buildRemarksField(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildActionButtons(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                ],
              ),
            ),
          ),
          if (_isLoading)
            SizedBox(
                height: Constant.CONTAINER_SIZE_350,
                child: Center(child: ColorLoader3())),
          _buildCloseButton(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION_DES,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        FontWeight.w400,
        Constant.CONTAINER_SIZE_16,
      ),
    );
  }

  Widget _buildRemarksLabel(BuildContext context) {
    return Text(
      StringsUtil.REMARKS_TEXT,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w400,
        Constant.CONTAINER_SIZE_14,
      ),
    );
  }

  Widget _buildRemarksField(BuildContext context) {
    return TextField(
      controller: _remarksController,
      maxLines: Constant.MAX_LINE_3,
      maxLength: 200,
      decoration: InputDecoration(
        hintText: StringsUtil.ENTER_TEXT,
        hintStyle: AppStyles.customTextStyle(
          context,
          const Color(0xFFC6C6C6),
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Cancel
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.outlineButtonStyle(),
            child: Text(
              StringsUtil.CANCEL_TEXT,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_10),
        // Reject
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.RED_PRIMARY,
              minimumSize: Size(
                double.infinity,
                Constant.CONTAINER_SIZE_50,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
            ),
            onPressed: _isLoading ? null : () => _handleRejection(context),
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Positioned(
      top: -Constant.CONTAINER_SIZE_50,
      right: Constant.CONTAINER_SIZE_12,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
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
    );
  }

  Future<void> _handleRejection(BuildContext context) async {
    final remarks = _remarksController.text.trim();

    if (remarks.isEmpty) {
      Utils.showToast("Please enter remarks");
      return;
    }

    setState(() => _isLoading = true);

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();

    if (!isConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      setState(() => _isLoading = false);
      return;
    }

    try {
      final params = {
        'selectedId': widget.id,
        'userId': loginUserId,
        'status': "false",
        'remarks': remarks,
      };

      final responseData =
          await ref.read(approveAndLeaveProvider(params).future);

      if (responseData != null) {
        Utils.showToasts(
            // ignore: use_build_context_synchronously
            responseData.message ?? '', context, ToastGravity.CENTER);
        ref.invalidate(getApprovalListProvider);
        ref.invalidate(getShiftLitProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Error rejecting approval: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}




// import 'package:efuelsoft/common/app_imports.dart';

// class RejectedPendingApprovalBottomSheet extends ConsumerStatefulWidget {
//   const RejectedPendingApprovalBottomSheet({super.key, required this.id});

//   final int id;

//   @override
//   RejectedPendingApprovalBottomSheetState createState() =>
//       RejectedPendingApprovalBottomSheetState();
// }

// class RejectedPendingApprovalBottomSheetState
//     extends ConsumerState<RejectedPendingApprovalBottomSheet> {
//   String currentMonth = '';
//   String currentDate = '';
//   final TextEditingController _remarksController = TextEditingController();
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();

//     fetchLoginUserDetails();
//   }

//   int loginUserId = 0;

//   fetchLoginUserDetails() async {
//     final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);

//     setState(() {
//       loginUserId = userId;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: MediaQuery.of(context).viewInsets.bottom,
//       ),
//       child: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           Container(
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(Constant.CONTAINER_SIZE_20)),
//               color: Constant.WHITE_PRIMARY,
//             ),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         StringsUtil.CONFIRM_REJECTION,
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           FontWeight.w600,
//                           Constant.CONTAINER_SIZE_20,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: Constant.SIZE_08),
//                   Text(
//                     StringsUtil.CONFIRM_REJECTION_DES,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                   SizedBox(height: Constant.CONTAINER_SIZE_16),
//                   Text(
//                     StringsUtil.REMARKS_TEXT,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                   SizedBox(height: Constant.SIZE_08),
//                   TextField(
//                     controller: _remarksController,
//                     maxLines: Constant.MAX_LINE_3,
//                     maxLength: 200,
//                     decoration: InputDecoration(
//                       hintText: StringsUtil.ENTER_TEXT,
//                       hintStyle: AppStyles.customTextStyle(
//                         context,
//                         const Color(0xFFC6C6C6),
//                         Constant.FONT_WEIGHT_400,
//                         Constant.CONTAINER_SIZE_14,
//                       ),
//                       border: const OutlineInputBorder(),
//                     ),
//                   ),
//                   SizedBox(height: Constant.CONTAINER_SIZE_16),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: () {
//                             NavUtil.onBackPressed(context);
//                           },
//                           style: AppStyles.outlineButtonStyle(),
//                           child: Text(
//                             StringsUtil.CANCEL_TEXT,
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.GREEN_PRIMARY,
//                                 FontWeight.w500,
//                                 Constant.CONTAINER_SIZE_16),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: Constant.CONTAINER_SIZE_10),
//                       Expanded(
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Constant.RED_PRIMARY,
//                             minimumSize: Size(
//                                 double.infinity, Constant.CONTAINER_SIZE_50),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.CONTAINER_SIZE_10),
//                             ),
//                           ),
//                           onPressed: () async {
//                             if (_remarksController.text.isNotEmpty) {
//                               final networkConnected = await ref
//                                   .read(networkProvider.notifier)
//                                   .isNetworkAvailable();

//                               setState(() {
//                                 _isLoading = true;
//                               });
//                               if (!networkConnected) {
//                                 Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
//                                 return;
//                               } else {
//                                 try {
//                                   final params = {
//                                     'selectedId': widget.id,
//                                     'userId': loginUserId,
//                                     'status': "false",
//                                     'remarks': _remarksController.text
//                                   };
//                                   Utils.printLog("Json Params $params");

//                                   final responseData = await ref.read(
//                                       approveAndLeaveProvider(params).future);

//                                   if (responseData != null) {
//                                     Utils.showToasts(responseData.message!,
//                                         context, ToastGravity.CENTER);
//                                     setState(() {
//                                       _isLoading = false;
//                                     });

//                                     ref.invalidate(getApprovalListProvider);

//                                     ref.invalidate(getShiftLitProvider);

//                                     NavUtil.onBackPressed(context);
//                                   } else {
//                                     setState(() {
//                                       _isLoading = false;
//                                     });
//                                   }
//                                 } catch (e) {
//                                   setState(() {
//                                     _isLoading = false;
//                                   });
//                                   Utils.printLog(
//                                       'Error in Deletion button onPressed: $e');
//                                 }
//                               }
//                             } else {
//                               Utils.showToast("Please enter remarks");
//                             }
//                           },
//                           child: Text(StringsUtil.REJECT,
//                               style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.WHITE_PRIMARY,
//                                   FontWeight.w500,
//                                   Constant.CONTAINER_SIZE_16)),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: Constant.CONTAINER_SIZE_16),
//                 ],
//               ),
//             ),
//           ),
//           if (_isLoading)
//             SizedBox(height: 350, child: Center(child: ColorLoader3())),
//           Positioned(
//             top: -Constant.CONTAINER_SIZE_50,
//             right: Constant.CONTAINER_SIZE_12,
//             child: GestureDetector(
//               onTap: () {
//                 setState(() {});
//                 Navigator.pop(context);
//               },
//               child: Container(
//                 padding: EdgeInsets.all(Constant.SIZE_08),
//                 decoration: BoxDecoration(
//                   color: Constant.WHITE_PRIMARY,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Constant.BLACK_PRIMARY,
//                       blurRadius: Constant.SIZE_05,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   Icons.close,
//                   size: Constant.CONTAINER_SIZE_24,
//                   color: Constant.BLACK_PRIMARY,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
