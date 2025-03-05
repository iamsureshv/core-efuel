import 'dart:convert';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ViewShiftBottomSheet extends ConsumerStatefulWidget {
  const ViewShiftBottomSheet(
      {super.key,
      required this.id,
      required this.startDate,
      required this.endDate});

  final int id;
  final String? startDate;
  final String? endDate;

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
    var params = jsonEncode({
      'id': widget.id.toString(),
      'startDate': widget.startDate.toString(),
      'endDate': widget.endDate.toString(),
    });
    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewShiftListProvider(params));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return const Center(child: Text("No shift data available"));
        }
        final shift = shiftList.first;
        return Container(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              Column(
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
                          showImagePopup(context, shift.shiftStartSelfie!);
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
                      Text(formatDate(shift.shiftStartTime ?? ""),
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                      // Text(shift.shiftStartTime ?? "",
                      //     style: AppStyles.customTextStyle(context,
                      //         const Color(0xFF000000), FontWeight.w500, 16)),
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

                      Text(formatTime(shift.shiftStartTime ?? ""),
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                      // Text(shift.shiftStartTime ?? "",
                      //     style: AppStyles.customTextStyle(context,
                      //         const Color(0xFF000000), FontWeight.w500, 16)),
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

                      // Text(formatDay(shift.shiftStartDay ?? ""),
                      //     style: AppStyles.customTextStyle(context,
                      //         const Color(0xFF000000), FontWeight.w500, 16)),
                      Text(shift.shiftStartDay ?? "",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                    ],
                  ),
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
                          showImagePopup(context, shift.shiftEndSelfie!);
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

                      Text(formatDate(shift.shiftEndTime ?? ""),
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                      // Text(shift.shiftEndTime ?? "",
                      //     style: AppStyles.customTextStyle(context,
                      //         const Color(0xFF000000), FontWeight.w500, 16)),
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

                      Text(formatTime(shift.shiftEndTime ?? ""),
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF000000), FontWeight.w500, 16)),
                      // Text(shift.shiftEndTime ?? "",
                      //     style: AppStyles.customTextStyle(context,
                      //         const Color(0xFF000000), FontWeight.w500, 16)),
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
              Positioned(
                top: -50,
                right: 12,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedLeaveType = '';
                    });
                    Navigator.pop(context);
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
          ),
        );
      },
      loading: () =>
          SizedBox(height: 350, child: Center(child: ColorLoader3())),
      error: (error, stack) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Center(child: Text("Error: $error")),
      ),
    );
  }

  /// Function to format shift start/end time
  String formatDate(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("dd-MM-yyyy"); // Extracts only Date
    return outputFormat.format(dateTime);
  }

  String formatTime(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("hh:mm a"); // Extracts only Time
    return outputFormat.format(dateTime);
  }

  String formatDay(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return "";
    DateFormat inputFormat = DateFormat("dd-MM-yyyy HH:mm");
    DateTime dateTime = inputFormat.parse(dateTimeStr);
    DateFormat outputFormat = DateFormat("EEEE"); // Extracts Day (e.g., Monday)
    return outputFormat.format(dateTime);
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
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[200],
                                              child: const Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  color: Colors.grey,
                                                  size: 50,
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : Image.asset(
                                          ImageAndSvgUtils.NO_IMAGE_JPG,
                                          fit: BoxFit.cover,
                                        )),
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
  
