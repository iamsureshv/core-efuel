// import 'package:flutter/material.dart';
// import 'package:shimmer/shimmer.dart';

// class ShimmerList extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: 10, // Number of shimmer items
//       itemBuilder: (context, index) {
//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//           child: Shimmer.fromColors(
//             baseColor: Colors.grey[300]!,
//             highlightColor: Colors.grey[100]!,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   width: 48.0,
//                   height: 48.0,
//                   color: Colors.white,
//                 ),
//                 const SizedBox(width: 8.0),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container(
//                         width: double.infinity,
//                         height: 8.0,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(height: 4.0),
//                       Container(
//                         width: double.infinity,
//                         height: 8.0,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(height: 4.0),
//                       Container(
//                         width: 40.0,
//                         height: 8.0,
//                         color: Colors.white,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
