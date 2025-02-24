import 'dart:convert';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ViewShiftBottomSheet extends ConsumerStatefulWidget {
  const ViewShiftBottomSheet({super.key, required this.id});

  final int id;

  @override
  _ViewShiftBottomSheetSheetState createState() =>
      _ViewShiftBottomSheetSheetState();
}

class _ViewShiftBottomSheetSheetState
    extends ConsumerState<ViewShiftBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final shiftListAsync =
        ref.watch(viewShiftListProvider(widget.id.toString()));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return const Center(child: Text("No shift data available"));
        }
        final shift = shiftList.first;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text("Shift Start",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w600, 20)),
                    ),
                    GestureDetector(
                      onTap: () {
                        // WidgetsBinding.instance
                        //     .addPostFrameCallback((_) {
                        //   if (shift.shiftStartSelfie != null &&
                        //       shift.shiftStartSelfie!.isNotEmpty) {
                        showImagePopup(context, shift.shiftStartSelfie!);
                        // }
                        // });
                      },
                      child: Text("View Photo",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                          textAlign: TextAlign.end),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Half-Day Radio Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Date",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftStartTime ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),

                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Time",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftStartTime ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Day",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftStartDay ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
                // Date Picker
                // _buildDateField("Date"),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text("Shift End",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w600, 20)),
                    ),
                    GestureDetector(
                      onTap: () {
                        // WidgetsBinding.instance
                        //     .addPostFrameCallback((_) {
                        //   if (shift.shiftEndSelfie != null &&
                        //       shift.shiftEndSelfie!.isNotEmpty) {
                        showImagePopup(context, shift.shiftEndSelfie!);
                        //   }
                        // });
                        // showImagePopup(context, shift.shiftStartSelfie);
                      },
                      child: Text("View Photo",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                          textAlign: TextAlign.end),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                // Half-Day Radio Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Date",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftEndTime ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Time",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftEndTime ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Day",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 14)),
                    Text(shift.shiftEndDay ?? "",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF000000), FontWeight.w500, 16)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, stack) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Center(child: Text("Error: $error")),
      ),
    );
  }

  /**
   * This method is used to show  profile image , 
   * */
  void showImagePopup(BuildContext context, var profile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: Constant.CONATAINER_SIZE_400,
                color: Constant.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: Constant.CONTAINER_SIZE_20,
                                top: Constant.CONTAINER_SIZE_40,
                                bottom: Constant.CONTAINER_SIZE_20,
                                right: Constant.CONTAINER_SIZE_20),
                            child: Container(
                              height: double.infinity,
                              width: double.infinity,
                              child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(Constant.SIZE_10),
                                  child: (profile != null && profile.isNotEmpty)
                                      ? Image.memory(
                                          base64Decode(profile),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          profile,
                                          fit: BoxFit.cover,
                                        )
                                  // : (_selectedImage != null)
                                  //     ? Image.file(
                                  //         profile,
                                  //         fit: BoxFit.cover,
                                  //       )
                                  //     : Image.asset(
                                  //         profile,
                                  //         fit: BoxFit.cover,
                                  //       ),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: Constant.SIZE_07,
                right: Constant.SIZE_05,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Map<String, dynamic> getJsonData() {
    final data = {
      "shiftStart": null,
      "shiftEnd": "20-02-2025 17:00",
      "action": "END",
      "status": "PRESENT",
      "month": "Feb-2025",
      "location": {"latitude": "12.9716", "longitude": "77.5946"},
      "leave": null
    };
    return data;
  }
}

  // Show the second bottom sheet for Half a Day selection
  
