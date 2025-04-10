import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class AddStockLevelBottomSheet extends ConsumerStatefulWidget {
  const AddStockLevelBottomSheet({
    super.key,
    required this.selectedLeaveType,
  });
  final String selectedLeaveType;

  @override
  _AddStockLevelBottomSheetState createState() =>
      _AddStockLevelBottomSheetState();
}

class _AddStockLevelBottomSheetState
    extends ConsumerState<AddStockLevelBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _tankNumberController = TextEditingController();
  final TextEditingController _tankCapacityController = TextEditingController();
  final TextEditingController _currentLevelController = TextEditingController();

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

    selectedLeaveType = widget.selectedLeaveType;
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
                if (selectedLeaveType.isEmpty)
                  Text(
                    "Add stock",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                if (selectedLeaveType.isEmpty) const SizedBox(height: 10),
                // if (selectedLeaveType.isEmpty) _buildRadioOption("Full day"),
                // if (selectedLeaveType.isEmpty) _buildRadioOption("Half a Day"),
                if (selectedLeaveType.isEmpty) _buildRadioOption("Fuel Stock"),
                if (selectedLeaveType.isEmpty)
                  _buildRadioOption("Non-fuel Stock"),
                const SizedBox(height: 10),
                if (selectedLeaveType == "Fuel Stock") ...[
                  Text(
                    "Add Fuel Stock",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "Fuel Type*",
                          _tankCapacityController,
                          leaveRequestState.purposeError,
                          onChanged: (value) => ref
                              .read(shiftLeaveRequestProvider)
                              .setPurpose(value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          "Tank No*",
                          _tankNumberController,
                          leaveRequestState.purposeError,
                          onChanged: (value) => ref
                              .read(shiftLeaveRequestProvider)
                              .setPurpose(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "Tank Capacity*",
                          _tankCapacityController,
                          leaveRequestState.purposeError,
                          onChanged: (value) => ref
                              .read(shiftLeaveRequestProvider)
                              .setPurpose(value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          "Current Stock Level*",
                          _currentLevelController,
                          leaveRequestState.purposeError,
                          onChanged: (value) => ref
                              .read(shiftLeaveRequestProvider)
                              .setPurpose(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ] else if (selectedLeaveType == "Non-fuel Stock") ...[
                  Text(
                    "Non-fuel Stock Request",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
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
                ],
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    if (_tankCapacityController != null &&
                        _tankCapacityController.text.isNotEmpty &&
                        _currentLevelController.text != null &&
                        _currentLevelController.text.isNotEmpty &&
                        _tankNumberController.text != null &&
                        _tankNumberController.text.isNotEmpty) {
                      setState(() {
                        _isLoading = true;
                      });
                      try {
                        final params = {
                          'jsonData': getLeaveJsonData(),
                          'url': NetworkUrl.shiftLeaveRequestUrl,
                        };
                        Utils.printLog("Json Params $params");

                        final responseData = await ref
                            .read(leaveShiftRequestProvider(params).future);

                        if (responseData != null) {
                          String? message =
                              responseData.message?.isNotEmpty == true
                                  ? responseData.message
                                  : responseData.error;

                          Utils.printLog("Final Message: $message");

                          if (message != null && message.isNotEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Utils.showToasts(
                                  message, context, ToastGravity.CENTER);
                            });
                          }

                          ref.invalidate(getShiftLitProvider);

                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                          }

                          // ignore: use_build_context_synchronously
                          NavUtil.onBackPressed(context);
                        }
                      } catch (e) {
                        setState(() {
                          _isLoading = false;
                        });
                        Utils.printLog(
                            'Error in Deletion button onPressed: $e');
                      }
                    } else {
                      Fluttertoast.showToast(
                        msg: "Please select mandatory fields",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        backgroundColor: Colors.red,
                        textColor: Colors.white,
                      );
                    }
                  },
                  child: Text("Submit",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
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

  // Show the second bottom sheet for Non-fuel Stock selection
  Widget _buildDateField(
      String label, TextEditingController selectedController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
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
              onPressed: () => _selectDate(label),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "DD/MM/YYYY",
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

  Widget _buildTextField(
    String label,
    controller,
    String? errorText, {
    // bool isReadOnly = false,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          ],
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "Enter Number",
            hintStyle: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: errorText,
            // Default Border
            // border: const OutlineInputBorder(),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.3, // Reduce border width here
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF007A4D), // Green Border when focused
                width: 1.5,
              ),
            ),

            // // Focused Border (When clicked)
            // focusedBorder: OutlineInputBorder(
            //   borderRadius: BorderRadius.circular(10),
            //   borderSide: const BorderSide(
            //     color: Color(0xFF007A4D), // Green Border when focused
            //     width: 1.5,
            //   ),
            // ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.2, // Reduced width
              ),
            ),

            errorStyle: const TextStyle(
              color: Colors.transparent,
              fontSize: 0,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(const Duration(days: 0)),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        print('Selected Date: $date');

        String formattedDate = DateFormat('dd-MM-yyyy').format(date);

        if (label == "From Date") {
          if (_toDateController.text.isNotEmpty) {
            DateTime toDate =
                DateFormat('dd-MM-yyyy').parse(_toDateController.text);
            if (date.isAfter(toDate)) {
              Fluttertoast.showToast(
                  msg: "From Date cannot be after To Date",
                  backgroundColor: Colors.red);
              return;
            }
          }
          setState(() {
            _fromDateController.text = formattedDate;
          });
        } else if (label == "To Date") {
          if (_fromDateController.text.isNotEmpty) {
            DateTime fromDate =
                DateFormat('dd-MM-yyyy').parse(_fromDateController.text);
            if (date.isBefore(fromDate)) {
              Fluttertoast.showToast(
                  msg: "To Date cannot be before From Date",
                  backgroundColor: Colors.red);
              return;
            }
          }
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

  Widget _buildRadioOption(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLeaveType = title;
        });
      },
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedLeaveType,
            onChanged: (value) {
              setState(() {
                selectedLeaveType = value!;
              });
            },
          ),
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHalfDayRadio(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedHalfDay = title;
        });
      },
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedHalfDay,
            onChanged: (value) {
              setState(() {
                selectedHalfDay = value!;
              });
            },
          ),
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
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
