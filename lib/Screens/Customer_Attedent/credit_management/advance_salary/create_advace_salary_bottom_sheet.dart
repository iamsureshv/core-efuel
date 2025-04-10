import 'package:efuelsoft/model/credit_advance_salary_list_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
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

class CreateAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
  CreateAdvanceSalaryBottomSheet(
      {super.key, required this.isEdit, this.selectedAdvanceSalaryData});

  final bool isEdit;
  final AdvanceSalaryListModel? selectedAdvanceSalaryData;

  @override
  _CreateAdvanceSalaryBottomSheetState createState() =>
      _CreateAdvanceSalaryBottomSheetState();
}

class _CreateAdvanceSalaryBottomSheetState
    extends ConsumerState<CreateAdvanceSalaryBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  // final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _advanceAmountController =
      TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  String? selectedHalfDay;
  DateTime? selectedDate;

  int selectedAdvanceSalaryId = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if (widget.isEdit) {
      selectedAdvanceSalaryId = widget.selectedAdvanceSalaryData!.id ?? 0;
      _fromDateController.text =
          widget.selectedAdvanceSalaryData!.requestedDate ?? "";
      _advanceAmountController.text =
          widget.selectedAdvanceSalaryData!.requestedAmount.toString() ?? "";
      _purposeController.text = widget.selectedAdvanceSalaryData!.purpose ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveRequestState = ref.watch(shiftLeaveRequestProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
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
                // if (selectedLeaveType.isEmpty)
                Text(
                  widget.isEdit
                      ? "Update Advance Salary"
                      : "Create Advance Salary",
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
                      child: _buildDateField("From Date", _fromDateController),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTextField(
                        "Advance Amount Request",
                        "Enter Number",
                        _advanceAmountController,
                        leaveRequestState.advanceAmountError,
                        onChanged: (value) => ref
                            .read(shiftLeaveRequestProvider)
                            .setAdvanceAmount(value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildTextField(
                  "Purpose",
                  "Enter Text",
                  _purposeController,
                  leaveRequestState.purposeError,
                  onChanged: (value) =>
                      ref.read(shiftLeaveRequestProvider).setPurpose(value),
                ),

                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                        },
                        style: AppStyles.outlineButtonStyle(),
                        child: Text(
                          'Cancel',
                          style: AppStyles.customTextStyle(context,
                              Constant.GREEN_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          if (_fromDateController.text != null &&
                              _fromDateController.text.isNotEmpty &&
                              _purposeController.text != null &&
                              _purposeController.text.isNotEmpty) {

                                
                            FocusScope.of(context).unfocus();
                            await Utils.showCustomDialogueBox(
                                context: context,
                                title: "Confirm Submission?",
                                message:
                                    "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                                onConfirm: () async {
                                  FocusScope.of(context).unfocus();

                                  if (_fromDateController.text != null &&
                                      _fromDateController.text.isNotEmpty &&
                                      // _advanceAmountController
                                      _purposeController.text != null &&
                                      _purposeController.text.isNotEmpty) {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    try {
                                      final params = {
                                        'jsonData': getLeaveJsonData(),
                                        'advanceSalaryId':
                                            selectedAdvanceSalaryId,
                                        'url': widget.isEdit
                                            ? NetworkUrl.updateAdvancesalaryUrl
                                            : NetworkUrl.createAdvancesalaryUrl,
                                      };
                                      Utils.printLog("Json Params $params");

                                      final SuccessErrorMessageModel
                                          responseData;

                                      if (widget.isEdit) {
                                        responseData = await ref.read(
                                            updateAdvanceSalaryProvider(params)
                                                .future);
                                      } else {
                                        responseData = await ref.read(
                                            createAdvanceSalaryProvider(params)
                                                .future);
                                      }

                                      if (responseData != null) {
                                        String? message =
                                            responseData.message?.isNotEmpty ==
                                                    true
                                                ? responseData.message
                                                : responseData.error;

                                        Utils.printLog(
                                            "Final Message: $message");

                                        ref.invalidate(
                                            getAdvanceSalaryListProvider);

                                        if (message != null &&
                                            message.isNotEmpty) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            Utils.showToasts(message, context,
                                                ToastGravity.CENTER);
                                          });
                                        }

                                        // ref.invalidate(getShiftLitProvider);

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
                                });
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
                        child: Text(widget.isEdit ? "Update" : "Submit",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16)),
                      ),
                    ),
                  ],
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
            child: SizedBox(height: 300, child: Center(child: ColorLoader3())),
          ),
        Positioned(
          top: -50,
          right: 12,
          child: GestureDetector(
            onTap: () {
              Utils.printLog("Bottom cloase button clicked");
              setState(() {
                _fromDateController.clear();
                _purposeController.clear();
                _advanceAmountController.clear();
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
    String placeholder,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
  }) {
    bool isNumericField = label == "Advance Amount Request";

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
          inputFormatters: isNumericField
              ? [FilteringTextInputFormatter.digitsOnly] // Allow only numbers
              : [
                  FilteringTextInputFormatter.deny(
                      StringsUtil.EMOJI_DENY_REGEX) // Default filter
                ],
          keyboardType: isNumericField
              ? TextInputType.number // Number keyboard for numeric input
              : TextInputType.text, // Default keyboard for other inputs
          // inputFormatters: [
          //   FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          // ],
          // keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: placeholder,
            hintStyle: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: errorText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.3,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF007A4D),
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

        setState(() {
          _fromDateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> getLeaveJsonData() {
    final data = {
      "requestedDate": _fromDateController.text,
      "purpose": _purposeController.text,
      "requestedAmount": _advanceAmountController.text,
      "userId": 1
    };

    return data;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _fromDateController.dispose();
    _purposeController.dispose();
    super.dispose();
  }
}
