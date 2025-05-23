// // import 'package:efuelsoft/utility/constant.dart';
// // import 'package:efuelsoft/utility/styles_utility.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';

// // class OperationalHoursPage extends ConsumerStatefulWidget {
// //   @override
// //   _OperationalHoursPageState createState() => _OperationalHoursPageState();
// // }

// // class _OperationalHoursPageState extends ConsumerState<OperationalHoursPage> {
// //   List<ShiftTime> shiftTimes = List.generate(3, (_) => ShiftTime());

// //   Future<void> _selectTime(int index, bool isStartTime) async {
// //     final TimeOfDay? picked = await showTimePicker(
// //       context: context,
// //       initialTime: TimeOfDay.now(),
// //     );

// //     if (picked != null) {
// //       setState(() {
// //         if (isStartTime) {
// //           shiftTimes[index].startTime = picked;
// //         } else {
// //           shiftTimes[index].endTime = picked;
// //         }
// //       });
// //     }
// //   }

// //   String _formatTime(TimeOfDay? time) {
// //     if (time == null) return '__ : __';
// //     return time.format(context);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return SingleChildScrollView(
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // /// Title
// //           // Row(
// //           //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //           //   children: [
// //           //     Text(
// //           //       '6. Operational Hours',
// //           //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
// //           //     ),
// //           //     Icon(Icons.remove),
// //           //   ],
// //           // ),
// //           // SizedBox(height: 16),
      
// //           // /// Shift rows
// //           ...List.generate(3, (index) {
// //             return Padding(
// //               padding: const EdgeInsets.only(bottom: 16.0),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text(
// //                     'What are the operating hours for the Shift ${index + 1}?',
// //                     style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
// //                   ),
// //                   SizedBox(height: 8),
// //                   Row(
// //                     children: [
// //                       /// Start Time
// //                       Expanded(
// //                         child: GestureDetector(
// //                           onTap: () => _selectTime(index, true),
// //                           child: AbsorbPointer(
// //                             child: TextFormField(
// //                               decoration: InputDecoration(
// //                                 hintText:
// //                                     _formatTime(shiftTimes[index].startTime),
// //                                 suffixIcon: Icon(Icons.access_time , color: Constant.BLACK_SECONDARY,),
// //                                 border: OutlineInputBorder(),
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                       SizedBox(width: 12),
      
// //                       /// End Time
// //                       Expanded(
// //                         child: GestureDetector(
// //                           onTap: () => _selectTime(index, false),
// //                           child: AbsorbPointer(
// //                             child: TextFormField(
// //                               decoration: InputDecoration(
// //                                 hintText:
// //                                     _formatTime(shiftTimes[index].endTime),
// //                                 suffixIcon: Icon(Icons.access_time , color: Constant.BLACK_SECONDARY,),
// //                                 border: OutlineInputBorder(),
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class ShiftTime {
// //   TimeOfDay? startTime;
// //   TimeOfDay? endTime;
// // }


// // lib/operational_hours_page.dart
// import 'package:efuelsoft/provider/initialsetup_Provider/shift_time_provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';


// class OperationalHoursPage extends ConsumerStatefulWidget {
//   @override
//   _OperationalHoursPageState createState() => _OperationalHoursPageState();
// }

// class _OperationalHoursPageState extends ConsumerState<OperationalHoursPage> {


//   Future<void> _selectTime(
//       BuildContext context, WidgetRef ref, int index, bool isStartTime) async {
//     final TimeOfDay? picked = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );

//     if (picked != null) {
//       ref.read(shiftTimeProvider.notifier).updateTime(index, picked, isStartTime);
//     }
//   }

//   String _formatTime(BuildContext context, TimeOfDay? time) {
//     if (time == null) return '__ : __';
//     return time.format(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final shiftTimes = ref.watch(shiftTimeProvider);

//     return Scaffold(
//       appBar: AppBar(title: const Text("Operational Hours")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ...List.generate(3, (index) {
//               return Padding(
//                 padding: const EdgeInsets.only(bottom: 16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'What are the operating hours for Shift ${index + 1}?',
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_18,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         /// Start Time
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () => _selectTime(context, ref, index, true),
//                             child: AbsorbPointer(
//                               child: TextFormField(
//                                 decoration: InputDecoration(
//                                   hintText: _formatTime(context, shiftTimes[index].startTime),
//                                   suffixIcon: Icon(Icons.access_time,
//                                       color: Constant.BLACK_SECONDARY),
//                                   border: const OutlineInputBorder(),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),

//                         /// End Time
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () => _selectTime(context, ref, index, false),
//                             child: AbsorbPointer(
//                               child: TextFormField(
//                                 decoration: InputDecoration(
//                                   hintText: _formatTime(context, shiftTimes[index].endTime),
//                                   suffixIcon: Icon(Icons.access_time,
//                                       color: Constant.BLACK_SECONDARY),
//                                   border: const OutlineInputBorder(),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               );
//             }),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:efuelsoft/provider/initialsetup_Provider/shift_time_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OperationalHoursPage extends ConsumerStatefulWidget {
  @override
  _OperationalHoursPageState createState() => _OperationalHoursPageState();
}

class _OperationalHoursPageState extends ConsumerState<OperationalHoursPage> {

  Future<void> _selectTime(
      BuildContext context, WidgetRef ref, int index, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      ref.read(shiftTimeProvider.notifier).updateTime(index, picked, isStartTime);
    }
  }

  String _formatTime(BuildContext context, TimeOfDay? time) {
    if (time == null) return '__ : __';
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final shiftTimes = ref.watch(shiftTimeProvider);

    return  Container(
        constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height), // Set minimum height for scrollable area
        child: Column(
          children: [
            ...List.generate(3, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What are the operating hours for Shift ${index + 1}?',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        /// Start Time
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectTime(context, ref, index, true),
                            child: AbsorbPointer(
                              child: TextFormField(
                                // decoration: InputDecoration(
                                //   hintText: _formatTime(context, shiftTimes[index].startTime),
                                //   suffixIcon: Icon(Icons.access_time, color: Constant.BLACK_SECONDARY),
                                //   border: const OutlineInputBorder(),
                                // ),
                                  decoration: InputDecoration(
                                  suffixIcon: Icon(Icons.access_time, color: Constant.BLACK_SECONDARY),
                                   hintText: _formatTime(context, shiftTimes[index].startTime),
                         contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            // hintText: "Enter Number",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            // Default Border
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.3, // Reduce border width here
                              ),
                            ),

                            // Focused Border (When clicked)
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(
                                    0xFF007A4D), // Green Border when focused
                                width: 1.5,
                              ),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.2, // Reduced width
                              ),
                            ),

                            // Error Border
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red, // Error color
                                width: 1.5,
                              ),
                            ),
                        ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
      
                        /// End Time
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectTime(context, ref, index, false),
                            child: AbsorbPointer(
                              child: TextFormField(
                                // decoration: InputDecoration(
                                //   hintText: _formatTime(context, shiftTimes[index].endTime),
                                //   suffixIcon: Icon(Icons.access_time, color: Constant.BLACK_SECONDARY),
                                //   border: const OutlineInputBorder(),
                                // ),
                                 decoration: InputDecoration(
                                  suffixIcon: Icon(Icons.access_time, color: Constant.BLACK_SECONDARY),
                                   hintText: _formatTime(context, shiftTimes[index].endTime),
                         contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            // hintText: "Enter Number",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            // Default Border
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.3, // Reduce border width here
                              ),
                            ),

                            // Focused Border (When clicked)
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(
                                    0xFF007A4D), // Green Border when focused
                                width: 1.5,
                              ),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.2, // Reduced width
                              ),
                            ),

                            // Error Border
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red, // Error color
                                width: 1.5,
                              ),
                            ),
                        ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    
  }
}

