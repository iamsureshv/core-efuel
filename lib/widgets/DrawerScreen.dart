// import 'package:efuelsoft/model/draw_items.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';


// class DrawerUtils {
//   static Widget createDrawer(
//      String name,
//      String role,
//      String empId,
//      String image,
//      BuildContext context,
//        List<DrawerItem> drawerItems,
//   ) {
//     return Drawer(
//       child: Column(
//         children: [
//           Expanded(
//             child: ListView(
//               physics: const NeverScrollableScrollPhysics(),
//               children: <Widget>[
//                 GestureDetector(
//                   onTap: () {},
//                   child: Card(
//                     color: Colors.blueGrey,
//                     elevation: Constant.SIZE_02,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//                     ),
//                      child: Padding(
//                       padding: EdgeInsets.fromLTRB(
//                           Constant.SIZE_08,
//                           Constant.CONTAINER_SIZE_20,
//                           Constant.SIZE_05,
//                           Constant.CONTAINER_SIZE_30),
//                       child: Row(
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.all(Constant.SIZE_08),
//                             child: Container(
//                               padding: EdgeInsets.zero,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 gradient: const LinearGradient(
//                                   begin: Alignment.topCenter,
//                                   end: Alignment.bottomCenter,
//                                   colors: [Constant.WHITE_PRIMARY, Constant.WHITE_PRIMARY],
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.grey.withOpacity(Constant.SIZE_01),
//                                     spreadRadius: Constant.SIZE_01,
//                                     blurRadius: Constant.SIZE_05,
//                                   ),
//                                 ],
//                               ),
//                               child: ClipOval(
//                                 child: SizedBox.fromSize(
//                                   size: Size.fromRadius(Constant.CONTAINER_SIZE_50),
                                 
//                                   child: Image.asset(
//                                     image,
//                                     fit: BoxFit.fill,
//                                     height: Constant.CONTAINER_SIZE_100,
//                                     width: Constant.CONTAINER_SIZE_100,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           SizedBox(
//                             width: Constant.CONTAINER_SIZE_10,
//                           ),
//                           Expanded(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(name,style: AppStyles.dashboardFont(context),),
//                                 SizedBox(height: Constant.SIZE_07),
//                                 Text(empId,style: AppStyles.dashboardFontText(context),),
//                                 SizedBox(height: Constant.SIZE_07),
//                                 Text(role,style: AppStyles.dashboardFontText(context),),
//                                 SizedBox(
//                                   height: Constant.SIZE_07,
//                                 ),
//                               ],
//                             ),
//                           )
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 ListView.builder(
//                   shrinkWrap: true,
//                   itemCount: drawerItems.length,
//                   itemBuilder: (BuildContext context, int index) {
//                     var drawer = drawerItems[index];
//                     return Card(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20.0),
//                       ),
//                       elevation: Constant.SIZE_02,
//                       child: InkWell(
//                         borderRadius: BorderRadius.circular(20),
//                         onTap: () {
//                           Navigator.pop(context);
//                           NavUtil.navigateToPushScreen(context, drawer.screen);
//                         },
//                         child: Container(
//                           padding: EdgeInsets.fromLTRB(
//                               Constant.SIZE_08,
//                               Constant.CONTAINER_SIZE_15,
//                               Constant.SIZE_02,
//                               Constant.CONTAINER_SIZE_15),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 drawer.icon,
//                                 color: Constant.BLACK_PRIMARY,
//                               ),
//                               SizedBox(
//                                 width: Constant.CONTAINER_SIZE_10,
//                               ),
//                               Expanded(
//                                 child: Text(
//                                   drawer.title,
//                                   // StringsUtil.PROFILE_TITLE,
//                                   style:const TextStyle(),
//                                 ),
//                               ),
//                               const Icon(
//                                 Icons.chevron_right,
//                                 color: Constant.BLACK_PRIMARY,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
                
//               ],
//             ),
//           ),
     
      
//         ],
//       ),
    
     
//       );
      
    
//   }
// }



// // ListView(
// //         physics: const NeverScrollableScrollPhysics(),
// //         children: <Widget>[
// //           GestureDetector(
// //             onTap: () {},
// //             child: Card(
// //               color:Colors.blueGrey,
// //               elevation: Constant.SIZE_02,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
// //               ),
// //               child: Padding(
// //                 padding: EdgeInsets.fromLTRB(
// //                     Constant.SIZE_08,
// //                     Constant.CONTAINER_SIZE_20,
// //                     Constant.SIZE_05,
// //                     Constant.CONTAINER_SIZE_30),
// //                 child: Row(
// //                   children: [
// //                     Padding(
// //                       padding: EdgeInsets.all(Constant.SIZE_08),
// //                       child: Container(
// //                         padding: EdgeInsets.zero,
// //                         decoration: BoxDecoration(
// //                           shape: BoxShape.circle,
// //                           gradient: const LinearGradient(
// //                             begin: Alignment.topCenter,
// //                             end: Alignment.bottomCenter,
// //                             colors: [Constant.white, Constant.white],
// //                           ),
// //                           boxShadow: [
// //                             BoxShadow(
// //                               color: Colors.grey.withOpacity(Constant.SIZE_01),
// //                               spreadRadius: Constant.SIZE_01,
// //                               blurRadius: Constant.SIZE_05,
// //                             ),
// //                           ],
// //                         ),
// //                         child: ClipOval(
// //                           child: SizedBox.fromSize(
// //                             size: Size.fromRadius(Constant.CONTAINER_SIZE_50),
                           
// //                             child: Image.asset(
// //                               "assets/Admin.png",
// //                               fit: BoxFit.fill,
// //                               height: Constant.CONTAINER_SIZE_100,
// //                               width: Constant.CONTAINER_SIZE_100,
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: Constant.CONTAINER_SIZE_10,
// //                     ),
// //                     Expanded(
// //                       child: Column(
// //                         mainAxisAlignment: MainAxisAlignment.start,
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Text(name),
// //                           SizedBox(height: Constant.SIZE_07),
// //                           Text(emailId),
// //                           SizedBox(height: Constant.SIZE_07),
// //                           Text(empId),
// //                           SizedBox(
// //                             height: Constant.SIZE_07,
// //                           ),
// //                         ],
// //                       ),
// //                     )
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //           ListView.builder(
// //             shrinkWrap: true,
// //             itemCount: _drawerItems.length,
// //             itemBuilder: (BuildContext context, int index) {
// //               var drawer = _drawerItems[index];
// //               return Card(
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(20.0),
// //                 ),
// //                 elevation: Constant.SIZE_02,
// //                 child: InkWell(
// //                   borderRadius: BorderRadius.circular(20),
// //                   onTap: () {
// //                     Navigator.pop(context);
// //                     NavUtil.navigateToPushScreen(context, drawer.screen);
// //                   },
// //                   child: Container(
// //                     padding: EdgeInsets.fromLTRB(
// //                         Constant.SIZE_08,
// //                         Constant.CONTAINER_SIZE_15,
// //                         Constant.SIZE_02,
// //                         Constant.CONTAINER_SIZE_15),
// //                     child: Row(
// //                       children: [
// //                         Icon(
// //                           drawer.icon,
// //                           color: Constant.black,
// //                         ),
// //                         SizedBox(
// //                           width: Constant.CONTAINER_SIZE_10,
// //                         ),
// //                         Expanded(
// //                           child: Text(
// //                             drawer.title,
// //                             // StringsUtil.PROFILE_TITLE,
// //                             style:const TextStyle(),
// //                           ),
// //                         ),
// //                         const Icon(
// //                           Icons.chevron_right,
// //                           color: Constant.black,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //            Padding(
// //           padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
// //           child: Text(
// //            '${StringsUtil.FOOTER_TEXT}${DateTime.now().year}',
// //             style: AppStyles.footerTextStyle(context),
// //             textAlign: TextAlign.center,
// //           ),
// //         ),
// //         ],
// //       ),
// // // Define a model for Drawer items


