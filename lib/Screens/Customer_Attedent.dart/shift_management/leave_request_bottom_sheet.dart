import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class LeaveRequestBottomSheet extends ConsumerStatefulWidget {
  const LeaveRequestBottomSheet({
    super.key,
  });

  @override
  _LeaveRequestBottomSheetState createState() =>
      _LeaveRequestBottomSheetState();
}

class _LeaveRequestBottomSheetState
    extends ConsumerState<LeaveRequestBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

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
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Stack(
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
                  if (selectedLeaveType == null)
                    Text(
                      "Leave Request",
                      style: AppStyles.customTextStyle(
                        context,
                        const Color(0xFF333333),
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                  if (selectedLeaveType == null) const SizedBox(height: 10),

                  // Radio Buttons for Leave Type
                  if (selectedLeaveType == null) _buildRadioOption("Full day"),
                  if (selectedLeaveType == null)
                    _buildRadioOption("Half a Day"),

                  const SizedBox(height: 10),

                  // Show Content Based on Selected Leave Type
                  if (selectedLeaveType == "Full day") ...[
                    Text(
                      "Full Day Leave Request",
                      style: AppStyles.customTextStyle(
                        context,
                        const Color(0xFF333333),
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: _buildDateField(
                                "From Date", _fromDateController)),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                _buildDateField("To Date", _toDateController)),
                      ],
                    ),
                    // const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    _buildTextField("Purpose of leave"),
                  ] else if (selectedLeaveType == "Half a Day") ...[
                    Text(
                      "Half a Day Leave Request",
                      style: AppStyles.customTextStyle(
                        context,
                        const Color(0xFF333333),
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(child: _buildHalfDayRadio("First Half")),
                        Expanded(
                          child: _buildHalfDayRadio("Second Half"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildDateField("Date", _fromDateController),
                    const SizedBox(height: 10),
                    _buildTextField("Purpose of leave"),
                  ],

                  const SizedBox(height: 10),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedLeaveType == null
                          ? Colors.grey
                          : Constant.GREEN_PRIMARY,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: selectedLeaveType == null
                        ? () {
                            Fluttertoast.showToast(
                              msg: "Please select request day",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.BOTTOM,
                              backgroundColor: Colors.red,
                              textColor: Colors.white,
                            );
                          }
                        : () async {
                            try {
                              final params = {
                                'jsonData': getLeaveJsonData(),
                                'url': NetworkUrl.shiftLeaveRequestUrl,
                              };
                              Utils.printLog("Json Params $params");

                              final responseData = await ref.read(
                                  leaveShiftRequestProvider(params).future);

                              if (responseData != null) {
                                Utils.printLog(responseData.message!);
                              }
                            } catch (e) {
                              Utils.printLog(
                                  'Error in Deletion button onPressed: $e');
                            }
                            Navigator.pop(context);
                          },
                    child: Text("Submit",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.white,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: 12,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _fromDateController.clear();
                  _toDateController.clear();
                  _purposeController.clear();
                  selectedLeaveType = null;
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
  }

  // Show the second bottom sheet for Half a Day selection
  Widget _buildDateField(
      String label, TextEditingController selectedController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF333333),
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          readOnly: true,
          controller: selectedController,
          onTap: () => _selectDate(label),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: const Color(0xFF666666),
                height: 18.8,
                width: 15,
              ),
              onPressed: () {
                setState(() {
                  // _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "DD/MM/YYYY",
            hintStyle: AppStyles.placeholder(context),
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
                color: Color(0xFF007A4D), // Green Border when focused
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
      ],
    );
  }

  Widget _buildTextField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF333333),
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _purposeController,
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          ],
          keyboardType:
              TextInputType.visiblePassword, // Removes language switcher
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "Enter Purpose",
            hintStyle: AppStyles.placeholder(context),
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
                color: Color(0xFF007A4D), // Green Border when focused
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
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(Duration(days: 1)), // Restrict to future dates only
      maxTime: DateTime(2100, 12, 31), // Set a reasonable upper limit
      showTitleActions: true,
      onConfirm: (date) {
        print('Selected Date: $date');

        String formattedDate = DateFormat('dd/MM/yyyy').format(date);

        if (label == "From Date") {
          setState(() {
            _fromDateController.text = formattedDate;
          });
        } else if (label == "To Date") {
          setState(() {
            _toDateController.text = formattedDate;
          });
        } else if (label == "Date") {
          setState(() {
            _fromDateController.text = formattedDate;
          });
        }
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Widget _buildRadioOption(
    String title,
  ) {
    return Row(
      children: [
        Radio<String>(
          value: title,
          groupValue: selectedLeaveType,
          onChanged: (value) {
            setState(() {
              selectedLeaveType = value;
            });
          },
        ),
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF333333),
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ],
    );
  }

  Widget _buildHalfDayRadio(String title) {
    return Row(
      children: [
        Radio<String>(
          value: title,
          groupValue: selectedHalfDay,
          onChanged: (value) {
            setState(() {
              // Updates only the bottom sheet state
              selectedHalfDay = value;
              Utils.printLog("Selected Half Day: $selectedHalfDay");
            });
          },
        ),
        Text(title, style: const TextStyle(fontSize: 16)),
      ],
    );
  }

  Map<String, dynamic> getLeaveJsonData() {
    String modifiedLeaveType = '';
    if (selectedHalfDay == "First Half") {
      modifiedLeaveType = 'FIRST_HALF';
    } else if (selectedHalfDay == "Second Half") {
      modifiedLeaveType = 'SECOND_HALF';
    } else {
      modifiedLeaveType = 'FULL_DAY';
    }
    final data = {
      "leaveType": modifiedLeaveType,
      "startTime": _fromDateController.text,
      "endTime": _toDateController.text,
      "purpose": _purposeController.text,
      "userId": 4
    };
    return data;
  }
}
