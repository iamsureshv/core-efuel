import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
  final AdvanceSalaryList data;

  const ViewPendingAdvanceSalaryBottomSheet({super.key, required this.data});

  @override
  ConsumerState<ViewPendingAdvanceSalaryBottomSheet> createState() =>
      _ViewPendingAdvanceSalaryBottomSheetState();
}

class _ViewPendingAdvanceSalaryBottomSheetState
    extends ConsumerState<ViewPendingAdvanceSalaryBottomSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _buildBottomSheetContent(context),
        ),
        if (_isLoading)
          SizedBox(height: 350, child: Center(child: ColorLoader3())),
        _buildCloseButton(context),
      ],
    );
  }

  Widget _buildBottomSheetContent(BuildContext context) {
    final bool hasRemarks =
        widget.data.remarks != null && widget.data.remarks!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child:
          hasRemarks ? _buildRemarksView(context) : _buildDetailsView(context),
    );
  }

  Widget _buildRemarksView(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHandleBar(),
          const SizedBox(height: 20),
          Text("Remarks",
              style: AppStyles.customTextStyle(
                  context, Colors.grey, FontWeight.w400, 14)),
          const SizedBox(height: 10),
          Text(widget.data.remarks ?? "",
              style: AppStyles.customTextStyle(
                  context, Colors.black, FontWeight.w500, 16)),
        ],
      ),
    );
  }

  Widget _buildDetailsView(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHandleBar(),
          const SizedBox(height: 20),
          _buildHeaderWithDelete(context),
          const SizedBox(height: 20),
          _buildLabelValue("Date of Request", widget.data.requestedDate ?? ""),
          _buildDivider(),
          _buildLabelValue("Requested Amount",
              widget.data.requestedAmount?.toString() ?? ""),
          _buildDivider(),
          Text("Purpose",
              style: AppStyles.customTextStyle(
                  context, Colors.grey, FontWeight.w400, 14)),
          const SizedBox(height: 10),
          Text(widget.data.purpose ?? "",
              style: AppStyles.customTextStyle(
                  context, Colors.black, FontWeight.w500, 16)),
          const SizedBox(height: 20),
          if (widget.data.status == "Pending") _buildEditButton(context),
        ],
      ),
    );
  }

  Widget _buildHandleBar() {
    return Center(
      child: Container(
        width: 50,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildHeaderWithDelete(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Advance Salary",
            style: AppStyles.customTextStyle(
                context, Colors.black, FontWeight.w600, 20)),
        if (widget.data.status == "Pending")
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG,
                color: Constant.RED_PRIMARY),
          ),
      ],
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppStyles.customTextStyle(
                  context, Colors.grey, FontWeight.w400, 14)),
          Text(value,
              style: AppStyles.customTextStyle(
                  context, Colors.black, FontWeight.w500, 16)),
        ],
      ),
    );
  }

  Widget _buildDivider() =>
      const Divider(color: Color(0xFFC6C6C6), thickness: 0.5);

  Widget _buildEditButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          ref.read(selectedAdvanceSalaryProvider.notifier).state = widget.data;
          NavUtil.onBackPressed(context);
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: CreateAdvanceSalaryBottomSheet(
                isEdit: true,
                selectedAdvanceSalaryData: widget.data,
              ),
            ),
          );
        },
        style: AppStyles.outlineButtonStyle(),
        icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
        label: Text(
          'Edit',
          style: AppStyles.customTextStyle(
              context, Constant.GREEN_PRIMARY, FontWeight.w500, 16),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) {
    return Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: _deleteAdvanceSalary,
    );
  }

  Future<void> _deleteAdvanceSalary() async {
    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.showToasts(
          StringsUtil.NO_CONNECTION_TEXT, context, ToastGravity.BOTTOM);
      return;
    }

    try {
      setState(() => _isLoading = true);

      final params = {'userId': widget.data.id};
      final response =
          await ref.read(deleteAdvanceSalaryProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;
      if (message?.isNotEmpty == true) {
        Utils.showToasts(message!, context, ToastGravity.CENTER);
      }

      ref.invalidate(getAdvanceSalaryListProvider);

      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog("Deletion error: $e");
    }
  }

  Widget _buildCloseButton(BuildContext context) {
    return Positioned(
      top: -50,
      right: 12,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
          ),
          child: const Icon(Icons.close, size: 24, color: Colors.black),
        ),
      ),
    );
  }
}


// import 'package:efuelsoft/common/app_imports.dart';

// class ViewPendingAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
//   const ViewPendingAdvanceSalaryBottomSheet({
//     super.key,
//     required this.data,
//   });

//   final AdvanceSalaryListModel data;
//   @override
//   ViewPendingAdvanceSalaryBottomSheetState createState() =>
//       ViewPendingAdvanceSalaryBottomSheetState();
// }

// class ViewPendingAdvanceSalaryBottomSheetState
//     extends ConsumerState<ViewPendingAdvanceSalaryBottomSheet> {
//   String currentMonth = '';
//   String currentDate = '';
//   String? selectedLeaveType;
//   String? selectedHalfDay;
//   DateTime? selectedDate;
//   bool _isLoading = false;
//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           child: Padding(
//             padding: EdgeInsets.only(
//               bottom: MediaQuery.of(context).viewInsets.bottom,
//             ),
//             child: Stack(
//               children: [
//                 Container(
//                     padding: const EdgeInsets.all(20),
//                     child: (widget.data.remarks == null ||
//                             widget.data.remarks!.isEmpty)
//                         ? Container(
//                             width: double.infinity,
//                             height: 280,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Center(
//                                   child: Container(
//                                     width: 50,
//                                     height: 5,
//                                     decoration: BoxDecoration(
//                                       color: Colors.grey,
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Expanded(
//                                       child: Text("October",
//                                           style: AppStyles.customTextStyle(
//                                               context,
//                                               const Color(0xFF000000),
//                                               FontWeight.w600,
//                                               20)),
//                                     ),
//                                     if (widget.data.status == "Pending")
//                                       GestureDetector(
//                                         onTap: () async {
//                                           Utils.showCustomDialogueBox(
//                                               context: context,
//                                               title: "Confirm Deletion?",
//                                               message:
//                                                   "Are you sure you want to delete this? This action cannot be undone.",
//                                               onConfirm: () async {
//                                                 Utils.printLog(
//                                                     "Delete button clicked");

//                                                 final networkConnected =
//                                                     await ref
//                                                         .read(networkProvider
//                                                             .notifier)
//                                                         .isNetworkAvailable();

//                                                 if (!networkConnected) {
//                                                   Utils.printLog(StringsUtil
//                                                       .NO_CONNECTION_TEXT);
//                                                   return;
//                                                 } else {
//                                                   try {
//                                                     setState(() {
//                                                       _isLoading = true;
//                                                     });
//                                                     final params = {
//                                                       'userId': widget.data.id,
//                                                     };
//                                                     Utils.printLog(
//                                                         "Json Params rdc $params");

//                                                     final responseData =
//                                                         await ref.read(
//                                                             deleteAdvanceSalaryProvider(
//                                                                     params)
//                                                                 .future);

//                                                     if (responseData != null) {
//                                                       String? message = responseData
//                                                                   .message
//                                                                   ?.isNotEmpty ==
//                                                               true
//                                                           ? responseData.message
//                                                           : responseData.error;

//                                                       Utils.printLog(
//                                                           "Final Message: $message");

//                                                       if (message != null &&
//                                                           message.isNotEmpty) {
//                                                         WidgetsBinding.instance
//                                                             .addPostFrameCallback(
//                                                                 (_) {
//                                                           Utils.showToasts(
//                                                               message,
//                                                               context,
//                                                               ToastGravity
//                                                                   .CENTER);
//                                                         });
//                                                       }

//                                                       ref.invalidate(
//                                                           getAdvanceSalaryListProvider);

//                                                       if (mounted) {
//                                                         setState(() {
//                                                           _isLoading = false;
//                                                         });
//                                                       }

//                                                       // ignore: use_build_context_synchronously
//                                                       NavUtil.onBackPressed(
//                                                           context);
//                                                     } else {
//                                                       setState(() {
//                                                         _isLoading = false;
//                                                       });
//                                                     }
//                                                   } catch (e) {
//                                                     setState(() {
//                                                       _isLoading = false;
//                                                     });
//                                                     Utils.printLog(
//                                                         'Error in Deletion button onPressed: $e');
//                                                   }
//                                                 }
//                                               });
//                                         },
//                                         child: SvgPicture.asset(
//                                             ImageAndSvgUtils.TRASH_BIN_SVG,
//                                             color: Constant.RED_PRIMARY),
//                                       ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 20),
//                                 // Half-Day Radio Buttons
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text("Date of Request",
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             const Color(0xFF666666),
//                                             FontWeight.w400,
//                                             14)),
//                                     Text(widget.data.requestedDate ?? "",
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             const Color(0xFF000000),
//                                             FontWeight.w500,
//                                             16)),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 3),

//                                 const Divider(
//                                   color: Color(0xFFC6C6C6),
//                                   thickness: 0.5,
//                                 ),
//                                 const SizedBox(height: 5),
//                                 // const SizedBox(height: 20),
//                                 // Half-Day Radio Buttons
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text("Requested Amount",
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             const Color(0xFF666666),
//                                             FontWeight.w400,
//                                             14)),
//                                     Text(widget.data.requestedAmount.toString(),
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             const Color(0xFF000000),
//                                             FontWeight.w500,
//                                             16)),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 3),

//                                 const Divider(
//                                   color: Color(0xFFC6C6C6),
//                                   thickness: 0.5,
//                                 ),
//                                 const SizedBox(height: 5),

//                                 Text("Purpose",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         const Color(0xFF666666),
//                                         FontWeight.w400,
//                                         14)),
//                                 const SizedBox(height: 10),

//                                 Text(widget.data.purpose ?? "",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         const Color(0xFF000000),
//                                         FontWeight.w500,
//                                         16)),

//                                 const SizedBox(height: 20),
//                                 if (widget.data.status == "Pending")
//                                   SizedBox(
//                                     width: double.infinity,
//                                     child: OutlinedButton.icon(
//                                       onPressed: () {
//                                         ref
//                                             .read(selectedAdvanceSalaryProvider
//                                                 .notifier)
//                                             .state = widget.data;
//                                         NavUtil.onBackPressed(context);
//                                         showModalBottomSheet(
//                                           context: context,
//                                           backgroundColor: Colors.transparent,
//                                           isScrollControlled: true,
//                                           useSafeArea: true,
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius: BorderRadius.vertical(
//                                               top: Radius.circular(
//                                                   Constant.CONTAINER_SIZE_20),
//                                             ),
//                                           ),
//                                           builder: (BuildContext context) {
//                                             return Padding(
//                                               padding: EdgeInsets.only(
//                                                   bottom: MediaQuery.of(context)
//                                                       .viewInsets
//                                                       .bottom),
//                                               child:
//                                                   CreateAdvanceSalaryBottomSheet(
//                                                       isEdit: true,
//                                                       selectedAdvanceSalaryData:
//                                                           widget.data),
//                                             );
//                                           },
//                                         );
//                                       },
//                                       style: AppStyles.outlineButtonStyle(),
//                                       icon: SvgPicture.asset(
//                                           ImageAndSvgUtils.EDIT_SVG),
//                                       label: Text(
//                                         'Edit',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             const Color(0xFF268F5D),
//                                             FontWeight.w500,
//                                             16),
//                                       ),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           )
//                         : Container(
//                             width: double.infinity,
//                             height: 100,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Center(
//                                   child: Container(
//                                     width: 50,
//                                     height: 5,
//                                     decoration: BoxDecoration(
//                                       color: Colors.grey,
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Text("Remarks",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         const Color(0xFF666666),
//                                         FontWeight.w400,
//                                         14)),
//                                 const SizedBox(height: 10),
//                                 Text(widget.data.remarks ?? "",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         const Color(0xFF000000),
//                                         FontWeight.w500,
//                                         16)),
//                               ],
//                             ),
//                           )),
//                 if (_isLoading)
//                   SizedBox(height: 350, child: Center(child: ColorLoader3())),
//                 Positioned(
//                   top: -50,
//                   right: 12,
//                   child: GestureDetector(
//                     onTap: () {
//                       setState(() {});
//                       Navigator.pop(context);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: const BoxDecoration(
//                         color: Colors.white,
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black26,
//                             blurRadius: 5,
//                           ),
//                         ],
//                       ),
//                       child: const Icon(
//                         Icons.close,
//                         size: 24,
//                         color: Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// parseLeaveType(value) {
//   if (value == 'HALF_DAY') {
//     return 'Half a Day';
//   } else {
//     return 'Full day';
//   }
// }
