import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';

class ViewAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
  const ViewAdvanceSalaryBottomSheet({
    super.key,
    required this.shiftList,
  });

  final shiftList;
  @override
  _ViewAdvanceSalaryBottomSheetState createState() =>
      _ViewAdvanceSalaryBottomSheetState();
}

class _ViewAdvanceSalaryBottomSheetState
    extends ConsumerState<ViewAdvanceSalaryBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  String selectedLeaveType = '';
  String? selectedHalfDay;
  DateTime? selectedDate;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    // selectedLeaveType = widget.selectedLeaveType;
  }

  @override
  Widget build(BuildContext context) {
    final leaveRequestState = ref.watch(shiftLeaveRequestProvider);

    return Stack(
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
                if (widget.shiftList['status'] != "Rejected")
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text("${widget.shiftList['month']}",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF000000), FontWeight.w600, 20)),
                      ),
                      GestureDetector(
                        onTap: () async {},
                        child: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG,
                            color: Constant.red),
                      ),
                    ],
                  ),
                if (widget.shiftList['status'] != "Rejected")
                  Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Date of Request",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(widget.shiftList['date'] ?? "",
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
                            Text("MS(In Liter)",
                                style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF666666),
                                    FontWeight.w400,
                                    14)),
                            Text(widget.shiftList['salary'] ?? "",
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

                        Text("Purpose",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF666666), FontWeight.w400, 14)),
                        const SizedBox(height: 10),

                        Text(widget.shiftList['purpose'] ?? "",
                            style: AppStyles.customTextStyle(context,
                                const Color(0xFF000000), FontWeight.w500, 16)),
                        // Date Picker
                        // _buildDateField("Date"),
                        const SizedBox(height: 20),
                      ]),
                if (widget.shiftList['status'] == "Rejected")
                  Text("Remarks",
                      style: AppStyles.customTextStyle(context,
                          const Color(0xFF666666), FontWeight.w400, 14)),
                const SizedBox(height: 10),
                if (widget.shiftList['status'] == "Rejected")
                  Text(
                      "Lorem ipsum dolor sit amet consectetur. Quisque feugiat dignissim ultrices quis pharetra. Libero elementum diam sed faucibus nam nisl. Velit amet ipsum morbi eu. Vitae dictumst sed ornare pharetra mi nulla neque. Rhoncus diam tortor sed euismod at dignissim tortor.",
                      // widget.shiftList['name'] ?? "",
                      style: AppStyles.customTextStyle(context,
                          const Color(0xFF000000), FontWeight.w500, 16)),
                const SizedBox(height: 10),
                if (widget.shiftList['status'] != "Rejected")
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        NavUtil.onBackPressed(context);
                      },
                      style: AppStyles.outlineButtonStyle(),
                      icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
                      label: Text(
                        'Edit',
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF268F5D), FontWeight.w500, 16),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(height: 330, child: Center(child: ColorLoader3())),
          ),
        Positioned(
          top: -50,
          right: 12,
          child: GestureDetector(
            onTap: () {
              Utils.printLog("Bottom cloase button clicked");
              setState(() {
                _fromDateController.clear();
                _toDateController.clear();
                _purposeController.clear();
                selectedLeaveType = '';
              });
              Navigator.of(context, rootNavigator: true)
                  .pop(); // Ensures closing the modal bottom sheet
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
    );
  }

  Map<String, dynamic> getLeaveJsonData() {
    String modifiedLeaveType = '';
    bool isFullDay = selectedHalfDay == null || selectedHalfDay!.isEmpty;

    if (selectedHalfDay == "First Half" || selectedHalfDay == "Second Half") {
      modifiedLeaveType = 'HALF_DAY';
    } else {
      modifiedLeaveType = 'FULL_DAY';
    }

    final data = {
      "leaveType": modifiedLeaveType,
      "startTime": _fromDateController.text,
      if (isFullDay) "endTime": _toDateController.text,
      "purpose": _purposeController.text,
      "userId": NetworkUrl.USER_ID
    };

    return data;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _fromDateController.dispose();
    _toDateController.dispose();
    _purposeController.dispose();
    selectedLeaveType = '';
    super.dispose();
  }
}






// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class ViewAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
//   const ViewAdvanceSalaryBottomSheet({super.key, required this.shiftList});

//   final shiftList;
//   @override
//   _ViewAdvanceSalaryBottomSheetState createState() =>
//       _ViewAdvanceSalaryBottomSheetState();
// }

// class _ViewAdvanceSalaryBottomSheetState
//     extends ConsumerState<ViewAdvanceSalaryBottomSheet> {
//   String currentMonth = '';
//   String currentDate = '';
//   String? selectedLeaveType;
//   String? selectedHalfDay;
//   DateTime? selectedDate;
//   bool _isLoading = false;
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: Container(
//                   width: 50,
//                   height: 5,
//                   decoration: BoxDecoration(
//                     color: Colors.grey,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
        
//               const SizedBox(height: 8),
        
//               Text("Remarks",
//                   style: AppStyles.customTextStyle(context,
//                       const Color(0xFF666666), FontWeight.w400, 14)),
//               const SizedBox(height: 10),
        
//               Text(
//                   "Lorem ipsum dolor sit amet consectetur. Quisque feugiat dignissim ultrices quis pharetra. Libero elementum diam sed faucibus nam nisl. Velit amet ipsum morbi eu. Vitae dictumst sed ornare pharetra mi nulla neque. Rhoncus diam tortor sed euismod at dignissim tortor.",
//                   // widget.shiftList['name'] ?? "",
//                   style: AppStyles.customTextStyle(context,
//                       const Color(0xFF000000), FontWeight.w500, 16)),
//               // Date Picker
//               // _buildDateField("Date"),
//               const SizedBox(height: 20),
//               // SizedBox(
//               //   width: double.infinity,
//               //   child: OutlinedButton.icon(
//               //     onPressed: () {
//               //       NavUtil.onBackPressed(context);
//               //     },
//               //     style: AppStyles.outlineButtonStyle(),
//               //     icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
//               //     label: Text(
//               //       'Edit',
//               //       style: AppStyles.customTextStyle(context,
//               //           const Color(0xFF268F5D), FontWeight.w500, 16),
//               //     ),
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//         if (_isLoading)
//           SizedBox(height: 350, child: Center(child: ColorLoader3())),
//         Positioned(
//           top: -50,
//           right: 12,
//           child: GestureDetector(
//             onTap: () {
//               setState(() {});
//               Navigator.pop(context);
//             },
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black26,
//                     blurRadius: 5,
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.close,
//                 size: 24,
//                 color: Colors.black,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// Future<void> showCustomDialogueBox(
//   BuildContext context,
//   VoidCallback onConfirm, // Accept callback function
// ) async {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (BuildContext context) {
//       return Dialog(
//         surfaceTintColor: Constant.WHITE_PRIMARY,
//         insetPadding: EdgeInsets.all(Constant.SIZE_15),
//         shape:
//             RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Stack(
//             children: [
//               Container(
//                 width: double.infinity,
//                 color: Constant.transparent,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.only(top: 20.0),
//                       child: Text(
//                         "Confirm Leave Cancellation?",
//                         style: AppStyles.customTextStyle(context,
//                             Constant.BLACK_PRIMARY, FontWeight.w600, 20),
//                       ),
//                     ),
//                     const SizedBox(height: 10.0),
//                     Text(
//                       "Are you sure you want to cancel your leave?",
//                       style: AppStyles.customTextStyle(context,
//                           const Color(0xFF666666), FontWeight.w400, 16),
//                       textAlign: TextAlign.left,
//                     ),
//                     const SizedBox(height: 20.0),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Expanded(
//                           child: Container(
//                             // width: 200,
//                             child: OutlinedButton(
//                               onPressed: () {
//                                 NavUtil.onBackPressed(context);
//                               },
//                               style: AppStyles.outlineButtonStyle(),
//                               child: Text(
//                                 'No',
//                                 style: AppStyles.customTextStyle(
//                                     context,
//                                     const Color(0xFF268F5D),
//                                     FontWeight.w500,
//                                     16),
//                                 // style: AppStyles.subHeadingBlueStyle()
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 20.0),
//                         Expanded(
//                           child: SizedBox(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 Navigator.pop(context); // Close the dialog
//                                 onConfirm(); // Execute callback function
//                               },
//                               style: AppStyles.alertBoxButtonStyle(),
//                               child: Text(
//                                 'Yes',
//                                 style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.WHITE_PRIMARY,
//                                     FontWeight.w500,
//                                     16),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               Positioned(
//                 top: 0,
//                 right: -3,
//                 child: GestureDetector(
//                   onTap: () {
//                     Navigator.pop(context);
//                   },
//                   child: const Icon(Icons.close),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

// parseLeaveType(value) {
//   if (value == 'HALF_DAY') {
//     return 'Half a Day';
//   } else {
//     return 'Full day';
//   }
// }

//   // Show the second bottom sheet for Half a Day selection
  
