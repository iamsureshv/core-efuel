// import 'package:efuelsoft/Screens/admin/approval_screens/credit_approval_screen.dart';
// import 'package:efuelsoft/Screens/admin/view_pending_approval_bottomsheet.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:fluttertoast/fluttertoast.dart';

// class AdminApprovalScreen extends ConsumerStatefulWidget {
//   const AdminApprovalScreen({super.key});

//   @override
//   ConsumerState<AdminApprovalScreen> createState() =>
//       _AdminApprovalScreenState();
// }

// class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen> {
//   int selectedTabIndex = 0;
//   List allOrders = [];
//   int offset = 0;
//   final int limit = 10;
//   bool hasMoreData = true;
//   bool isFetchingMore = false;
//   String searchQuery = '';
//   final ScrollController _scrollController = ScrollController();
//   int totalPages = 0;
//   int currentPage = 1;
//   int intialTotalPages = 0;
//   String? selectedLeaveType;

//   final List<Map<String, String>> customers = [
//     {'status': 'leave', "name": "Kiran Kumar"},
//     {'status': 'leave', "name": "Shiva Kumar", "company": "Company Name"},
//     {'status': 'leave', "name": "Suresh", "company": "Company Name"},
//     {'status': 'credit', "name": "Shreedhar"},
//   ];

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final shiftListAsync = ref.watch(getApprovalListProvider(""));

//     return WillPopScope(
//       onWillPop: () async {
//         //TODO
//         // Navigator.pushAndRemoveUntil(
//         //   context,
//         //   MaterialPageRoute(
//         //     builder: (context) => const DashboardScreen(),
//         //   ),
//         //   (route) => route.isFirst,
//         // );
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           surfaceTintColor: Constant.transparent,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             "Approval",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//         ),
//         body: Container(
//           color: Constant.WHITE_SECONDARY,
//           child: Padding(
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
//             child: Column(
//               children: [
//                 Align(
//                   alignment: Alignment.topLeft,
//                   child: _buildTabButtons(),
//                 ),
//                 SizedBox(height: Constant.CONTAINER_SIZE_15),
               
//                 SizedBox(height: Constant.CONTAINER_SIZE_15),

//                 Expanded(
//                   child: shiftListAsync.when(
//                     data: (shiftList) => ListView.builder(
//                       itemCount: shiftList.length,
//                       itemBuilder: (context, index) {
//                         final shift = shiftList[index];
//                         return shiftList.isNotEmpty && shiftList != null
//                             ? _buildCustomerList(shift)
//                             : const Center(child: Text("No shift available"));
//                       },
//                     ),
//                     loading: () => Center(child: ColorLoader3()),
//                     error: (error, stack) => Center(
//                         child: Text(
//                       "$error",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     )),
//                   ),
//                 ),
               
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTabButtons() {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           _buildTabButton(StringsUtil.OTHER_TAB, 0),
//           SizedBox(width: Constant.SIZE_08),
//           _buildTabButton(StringsUtil.CREDIT_PAYMENT_TAB, 1),
//           // SizedBox(width: Constant.SIZE_08),
//           // _buildTabButton(StringsUtil.OTHER_TAB, 2),
//           // SizedBox(width: Constant.SIZE_08),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabButton(String title, int index) {
//     bool isSelected = selectedTabIndex == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedTabIndex = index;
//           currentPage = 1;
//           Utils.printLog("selectedTabIndex:: $selectedTabIndex");
//            if (index == 1) {
        
//         }
//         });
//       },
//       child: Container(
//         padding: EdgeInsets.symmetric(
//             horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
//         decoration: BoxDecoration(
//           color: isSelected ? Constant.BLACK_PRIMARY : Colors.grey[300],
//           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//         ),
//         child: Text(
//           title,
//           style: AppStyles.customTextStyle(
//               context,
//               isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14),
//         ),
//       ),
//     );
//   }

//   Widget _buildCustomerList(leave) {
//     return GestureDetector(
//       onTap: () {
//         _showFuelTypeBottomSheet(leave);
//       },
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 10),
//         padding: const EdgeInsets.all(10),
//         decoration: AppStyles.listCardContainerDecoration(context),
//         child: Row(
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Leave Request for ${foramtedLeave(leave.type)}",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                   Text(
//                     "${leave.employeeName}",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                   Text(
//                     "${leave.startTime}",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const Icon(
//               Icons.arrow_forward_ios,
//               size: 16,
//               color: Color(0xFF666666),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCreditStatusList() {
//     List<Map<String, dynamic>> creditStatusData = [
//       {"name": "John Doe", "credit": "₹10,000", "status": "Pending"},
//       {"name": "Jane Smith", "credit": "₹15,500", "status": "Cleared"},
//       {"name": "Mike Johnson", "credit": "₹5,000", "status": "Overdue"},
//     ];

//     return ListView.builder(
//       itemCount: creditStatusData.length,
//       itemBuilder: (context, index) {
//         final data = creditStatusData[index];
//         return Container(
//           margin: const EdgeInsets.only(bottom: 10),
//           padding: const EdgeInsets.all(10),
//           decoration: AppStyles.listCardContainerDecoration(context),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     data["name"],
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                   Text(
//                     "Credit: ${data["credit"]}",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       const Color(0xFF666666),
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                 ],
//               ),
//               Text(
//                 data["status"],
//                 style: AppStyles.customTextStyle(
//                   context,
//                   data["status"] == "Cleared" ? Colors.green : Colors.red,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildAdvanceSalaryList() {
//     List<Map<String, String>> advanceSalaryList = [
//       {"name": "Employee A", "salary": "₹20,000", "status": "Approved"},
//       {"name": "Employee B", "salary": "₹25,000", "status": "Pending"},
//     ];

//     return ListView.builder(
//       itemCount: advanceSalaryList.length,
//       itemBuilder: (context, index) {
//         final data = advanceSalaryList[index];
//         return Container(
//           margin: const EdgeInsets.only(bottom: 10),
//           padding: const EdgeInsets.all(10),
//           decoration: AppStyles.listCardContainerDecoration(context),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     data["name"]!,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                   Text(
//                     "Advance Salary: ${data["salary"]!}",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       const Color(0xFF666666),
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                 ],
//               ),
//               Text(
//                 data["status"]!,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   data["status"] == "Approved" ? Colors.green : Colors.red,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSearchBar() {
//     return TextField(
//       inputFormatters: [
//         FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
//       ],
//       keyboardType: TextInputType.visiblePassword,
//       decoration: InputDecoration(
//         prefixIcon: IconButton(
//           icon: SvgPicture.asset(
//             ImageAndSvgUtils.SEARCH_SVG,
//             color: const Color(0xFF666666),
//           ),
//           onPressed: () {},
//         ),

//         contentPadding: const EdgeInsets.symmetric(
//           vertical: 10,
//         ),
//         hintText: "Search Customer Name or Company Name",
//         hintStyle: AppStyles.placeholder(context),
//         filled: true,
//         fillColor: Constant.WHITE_PRIMARY,
//         // Default Border
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF666666),
//             width: 0.3,
//           ),
//         ),

//         // Focused Border (When clicked)
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF007A4D), // Green Border when focused
//             width: 1.5,
//           ),
//         ),

//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(
//             color: Color(0xFF666666),
//             width: 0.2, // Reduced width
//           ),
//         ),
//       ),
//     );
//   }

//   void _showFuelTypeBottomSheet(leave) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (BuildContext context) {
//         return ViewPendingApprovalBottomSheet(leave: leave);
//       },
//     );
//   }

//   _buildfilterButton(value) {
//     return GestureDetector(
//       onTap: () {
//         if (value == "Pending/Approved") {
//           _showLeaveRequestBottomSheet();
//         } else if (value == "Stock") {
//         } else {}
//         setState(() {
//           Utils.printLog("selectedTabIndex:: $value");
//         });
//       },
//       child: Container(
//         padding: EdgeInsets.symmetric(
//             horizontal: Constant.CONTAINER_SIZE_10, vertical: Constant.SIZE_08),
//         decoration: BoxDecoration(
//           color: Colors.grey[300],
//           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               value,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   FontWeight.w400, Constant.CONTAINER_SIZE_14),
//             ),
//             const SizedBox(
//               width: 10,
//             ),
//             SizedBox(
//               height: 20,
//               width: 20,
//               child: SvgPicture.asset(
//                 ImageAndSvgUtils.ARROW_DOWN_SVG,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showLeaveRequestBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (BuildContext context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Stack(
//             clipBehavior: Clip.none,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: const BoxDecoration(
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//                   color: Colors.white,
//                 ),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Center(
//                         child: Container(
//                           width: 50,
//                           height: 5,
//                           decoration: BoxDecoration(
//                             color: Colors.grey,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       if (selectedLeaveType == null)
//                         Text(
//                           "Credit Status",
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             FontWeight.w600,
//                             Constant.CONTAINER_SIZE_20,
//                           ),
//                         ),
//                       const SizedBox(
//                         height: 5,
//                       ),
//                       _buildRadioOption("Pending/Approved"),
//                       _buildRadioOption("Reject"),
//                       const SizedBox(
//                         height: 15,
//                       ),
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Constant.GREEN_PRIMARY,
//                           minimumSize: const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         onPressed: selectedLeaveType == null
//                             ? () {
//                                 Fluttertoast.showToast(
//                                   msg: "Please select request day",
//                                   toastLength: Toast.LENGTH_SHORT,
//                                   gravity: ToastGravity.BOTTOM,
//                                   backgroundColor: Colors.red,
//                                   textColor: Colors.white,
//                                 );
//                               }
//                             : () async {
                               
//                                 Navigator.pop(context);
//                               },
//                         child: Text("Continue",
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.WHITE_PRIMARY,
//                                 FontWeight.w500,
//                                 Constant.CONTAINER_SIZE_16)),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: -50,
//                 right: 12,
//                 child: GestureDetector(
//                   onTap: () {
//                     setState(() {});
//                     Navigator.pop(context);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: const BoxDecoration(
//                       color: Colors.white,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black26,
//                           blurRadius: 5,
//                         ),
//                       ],
//                     ),
//                     child: const Icon(
//                       Icons.close,
//                       size: 24,
//                       color: Colors.black,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildRadioOption(String title) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Radio<String>(
//           materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           visualDensity: VisualDensity.compact,
//           value: title,
//           groupValue: selectedLeaveType,
//           onChanged: (value) {
//             setState(() {
//               selectedLeaveType = value;
//             });
//           },
//         ),
//         Text(
//           title,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       ],
//     );
//   }

//   String foramtedLeave(String type) {
//     if (type == "HALF_DAY") {
//       return "Half Day";
//     } else if (type == "FULL_DAY") {
//       return "Full Day";
//     }
//     return type;
//   }
// }


import 'package:efuelsoft/Screens/admin/approval_screens/credit_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approval_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AdminApprovalScreen extends ConsumerStatefulWidget {
  const AdminApprovalScreen({super.key});

  @override
  ConsumerState<AdminApprovalScreen> createState() => _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen> {
  int selectedTabIndex = 0; 
  List allOrders = [];
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  String? selectedLeaveType;


  final List<String> tabTitles = [
    'Other',
    'Credit',
    'Advance Salary',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shiftListAsync = ref.watch(getApprovalListProvider(""));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
      appBar: CustomAppBar(title: StringsUtil.APPROVAL_TEXT ,
      backgroundColor: Constant.WHITE_SECONDARY,
           leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
      ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
      
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: _buildTabButtons(),
              ),
              SizedBox(height: 15),
              Expanded(child: _buildTabContent()), 
            ],
          ),
        ),
      ),
    );
  }

  // Method to build tab buttons for switching
  Widget _buildTabButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: tabTitles.map((title) {
          int index = tabTitles.indexOf(title);
          return _buildTabButton(title, index);
        }).toList(),
      ),
    );
  }

  // Method to build individual tab button
  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
        });
      },
      child: Padding(
        padding:  EdgeInsets.symmetric( horizontal:  Constant.SIZE_08),
        child: Container(
          padding:  EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
          decoration: BoxDecoration(
            color: isSelected ? Constant.BLACK_PRIMARY : Constant.WHITE_SECONDARY,
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
            border: Border.all(width: Constant.SIZE_01, color: Constant.BLACK_PRIMARY)
          ),
          child: Text(
            title,
         
            style: AppStyles.customTextStyle(context, isSelected ?Constant.WHITE_PRIMARY :Constant.BLACK_PRIMARY, FontWeight.w400, Constant.CONTAINER_SIZE_14),
          ),
        ),
      ),
    );
  }

 
  Widget _buildTabContent() {
    switch (selectedTabIndex) {
      case 0:
        return  OtherApprovalScreen();
      case 1:
        return CreditApprovalList();
      case 2:
        return _buildAdvanceSalaryContent();
      default:
        return Center(child: Text("Select a tab"));
    }
  }

  // Content for "Leave Requests" tab
  Widget _buildLeaveRequestsContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('Leave #${index + 1}'),
          subtitle: Text('Details of leave request #${index + 1}'),
        );
      },
    );
  }

  // Content for "Credit Approvals" tab
  Widget _buildCreditApprovalsContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5, 
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('${StringsUtil.CREDIT_TAB}  #${index + 1}'),
          subtitle: Text('Details of credit approval #${index + 1}'),
        );
      },
    );
  }

  // Content for "Advance Salary" tab
  Widget _buildAdvanceSalaryContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5, 
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('Advance Salary Request #${index + 1}'),
          subtitle: Text('Details of advance salary #${index + 1}'),
        );
      },
    );
  }
}
