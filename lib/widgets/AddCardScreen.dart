// import 'package:flutter/material.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';

// class AddCardScreen extends StatelessWidget {
//   const AddCardScreen({
//     super.key,
//     required this.handleDrawerItemTap1,
//   });
//   final Function(String) handleDrawerItemTap1;

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Expanded(
//           child: Row(
//             children: [
//               Expanded(
//                 child: Utils.cardDisplayContainers(
//                   context,
//                   StringsUtil.ADD_VISITOR,
//                   "In-Progress",
//                   handleDrawerItemTap1,
//                 ),
//               ),
//               Expanded(
//                 child: Utils.cardDisplayContainers(
//                   context,
//                   // Icons.list_alt,
//                   StringsUtil.ADD_VISITOR,
//                   "Pending",
//                   handleDrawerItemTap1,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
