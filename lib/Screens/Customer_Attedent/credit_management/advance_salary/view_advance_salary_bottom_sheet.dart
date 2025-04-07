// import 'package:efuelsoft/model/credit_advance_salary_list_model.dart';
// import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
// import 'package:efuelsoft/utility/network_url.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class ViewAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
//   const ViewAdvanceSalaryBottomSheet({
//     super.key,
//     required this.shiftList,
//   });

//   final AdvanceSalaryListModel shiftList;
//   @override
//   _ViewAdvanceSalaryBottomSheetState createState() =>
//       _ViewAdvanceSalaryBottomSheetState();
// }

// class _ViewAdvanceSalaryBottomSheetState
//     extends ConsumerState<ViewAdvanceSalaryBottomSheet> {
//   final TextEditingController _fromDateController = TextEditingController();
//   final TextEditingController _toDateController = TextEditingController();
//   final TextEditingController _purposeController = TextEditingController();

//   String currentMonth = '';
//   String currentDate = '';
//   bool _isLoading = false;
//   String selectedLeaveType = '';
//   String? selectedHalfDay;
//   DateTime? selectedDate;
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();

//     // selectedLeaveType = widget.selectedLeaveType;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final leaveRequestState = ref.watch(shiftLeaveRequestProvider);

//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: const BoxDecoration(
//             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             color: Colors.white,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 50,
//                     height: 5,
//                     decoration: BoxDecoration(
//                       color: Colors.grey,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Text("Remarks",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF666666), FontWeight.w400, 14)),
//                 const SizedBox(height: 10),
//                 Text(
//                     "Lorem ipsum dolor sit amet consectetur. Quisque feugiat dignissim ultrices quis pharetra. Libero elementum diam sed faucibus nam nisl. Velit amet ipsum morbi eu. Vitae dictumst sed ornare pharetra mi nulla neque. Rhoncus diam tortor sed euismod at dignissim tortor.",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF000000), FontWeight.w500, 16)),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           Padding(
//             padding: EdgeInsets.only(
//               bottom: MediaQuery.of(context).viewInsets.bottom,
//             ),
//             child: SizedBox(height: 330, child: Center(child: ColorLoader3())),
//           ),
//         Positioned(
//           top: -50,
//           right: 12,
//           child: GestureDetector(
//             onTap: () {
//               Utils.printLog("Bottom Close button clicked");
//               setState(() {
//                 _fromDateController.clear();
//                 _toDateController.clear();
//                 _purposeController.clear();
//                 selectedLeaveType = '';
//               });
//               Navigator.of(context, rootNavigator: true)
//                   .pop(); // Ensures closing the modal bottom sheet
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

//   Map<String, dynamic> getLeaveJsonData() {
//     String modifiedLeaveType = '';
//     bool isFullDay = selectedHalfDay == null || selectedHalfDay!.isEmpty;

//     if (selectedHalfDay == "First Half" || selectedHalfDay == "Second Half") {
//       modifiedLeaveType = 'HALF_DAY';
//     } else {
//       modifiedLeaveType = 'FULL_DAY';
//     }

//     final data = {
//       "leaveType": modifiedLeaveType,
//       "startTime": _fromDateController.text,
//       if (isFullDay) "endTime": _toDateController.text,
//       "purpose": _purposeController.text,
//       "userId": NetworkUrl.USER_ID
//     };

//     return data;
//   }

//   @override
//   void dispose() {
//     // TODO: implement dispose
//     _fromDateController.dispose();
//     _toDateController.dispose();
//     _purposeController.dispose();
//     selectedLeaveType = '';
//     super.dispose();
//   }
// }