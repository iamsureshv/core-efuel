import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class LeaveRequestBottomSheet extends ConsumerStatefulWidget {
  const LeaveRequestBottomSheet({super.key, required this.selectedLeaveType});
  final String selectedLeaveType;

  @override
  LeaveRequestBottomSheetState createState() => LeaveRequestBottomSheetState();
}

class LeaveRequestBottomSheetState
    extends ConsumerState<LeaveRequestBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  String selectedLeaveType = '';
  String? selectedHalfDay;
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    selectedLeaveType = widget.selectedLeaveType;
    _initializeUserDetails();
  }

  Future<void> _initializeUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final leaveRequestState = ref.watch(shiftLeaveRequestProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildForm(context, leaveRequestState),
        if (_isLoading) _buildLoaderOverlay(context),
      ],
    );
  }

  Widget _buildForm(BuildContext context, dynamic leaveRequestState) {
    return Container(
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
            const DragIndicatorWidget(),
            const SizedBox(height: 20),
            if (selectedLeaveType.isEmpty) ...[
              _buildTitle("Leave Request"),
              const SizedBox(height: 10),
              _buildRadioOption("Full day"),
              _buildRadioOption("Half a Day"),
            ],
            const SizedBox(height: 10),
            if (selectedLeaveType == "Full day")
              ..._buildFullDayFields(leaveRequestState),
            if (selectedLeaveType == "Half a Day")
              ..._buildHalfDayFields(leaveRequestState),
            const SizedBox(height: 10),
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String text) => Text(
        text,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      );

  List<Widget> _buildFullDayFields(dynamic leaveRequestState) => [
        _buildTitle("Full Day Leave Request"),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonDateFieldWidget(
                header: "From*",
                controller: _fromDateController,
                onTaped: (_) => _selectDate("From*"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonDateFieldWidget(
                header: "To*",
                controller: _toDateController,
                onTaped: (_) => _selectDate("To*"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CommonTextFieldWidget(
          header: "Purpose of leave*",
          placeholder: "Enter Text",
          errorText: leaveRequestState.purposeError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(shiftLeaveRequestProvider).setPurpose(value),
        ),
      ];

  List<Widget> _buildHalfDayFields(dynamic leaveRequestState) => [
        _buildTitle("Half a Day Leave Request"),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildHalfDayRadio("First Half")),
            Expanded(child: _buildHalfDayRadio("Second Half")),
          ],
        ),
        const SizedBox(height: 10),
        CommonDateFieldWidget(
          header: "Date*",
          controller: _fromDateController,
          onTaped: (_) => _selectDate("Date*"),
        ),
        const SizedBox(height: 10),
        CommonTextFieldWidget(
          header: "Purpose of leave*",
          placeholder: "Enter Text",
          errorText: leaveRequestState.purposeError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(shiftLeaveRequestProvider).setPurpose(value),
        ),
      ];

  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Constant.GREEN_PRIMARY,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: _handleSubmit,
      child: Text(
        "Submit",
        style: AppStyles.customTextStyle(
          context,
          Constant.WHITE_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  void _handleSubmit() async {
    if (selectedLeaveType.isEmpty ||
        _fromDateController.text.isEmpty ||
        _purposeController.text.isEmpty) {
      Utils.showToasts(
          "Please select mandatory fields", context, ToastGravity.BOTTOM);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final params = {
        'jsonData': getLeaveJsonData(),
        'url': NetworkUrl.shiftLeaveRequestUrl,
      };

      final responseData =
          await ref.read(leaveShiftRequestProvider(params).future);

      final message = responseData.message?.isNotEmpty == true
          ? responseData.message
          : responseData.error ?? "";

      if (message!.isNotEmpty) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message, context, ToastGravity.CENTER);
      }

      ref.invalidate(getShiftLitProvider);

      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog('Error during submit: $e');
    }
  }

  Widget _buildLoaderOverlay(BuildContext context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(height: 300, child: Center(child: ColorLoader3())),
      );

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        final formattedDate = DateFormat('dd-MM-yyyy').format(date);
        if (label == "From*") {
          if (_toDateController.text.isNotEmpty &&
              date.isAfter(
                  DateFormat('dd-MM-yyyy').parse(_toDateController.text))) {
            return Utils.showToasts("From Date cannot be after To Date",
                context, ToastGravity.BOTTOM);
          }
          _fromDateController.text = formattedDate;
        } else if (label == "To*") {
          if (_fromDateController.text.isNotEmpty &&
              date.isBefore(
                  DateFormat('dd-MM-yyyy').parse(_fromDateController.text))) {
            return Utils.showToasts("To Date cannot be before From Date",
                context, ToastGravity.BOTTOM);
          }
          _toDateController.text = formattedDate;
        } else if (label == "Date*") {
          _fromDateController.text = formattedDate;
        }
        setState(() {});
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Widget _buildRadioOption(String title) => GestureDetector(
        onTap: () => setState(() => selectedLeaveType = title),
        child: Row(
          children: [
            Radio<String>(
              value: title,
              groupValue: selectedLeaveType,
              onChanged: (value) => setState(() => selectedLeaveType = value!),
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

  Widget _buildHalfDayRadio(String title) => GestureDetector(
        onTap: () => setState(() => selectedHalfDay = title),
        child: Row(
          children: [
            Radio<String>(
              value: title,
              groupValue: selectedHalfDay,
              onChanged: (value) => setState(() => selectedHalfDay = value!),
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

  Map<String, dynamic> getLeaveJsonData() {
    final isHalfDay =
        selectedHalfDay == "First Half" || selectedHalfDay == "Second Half";
    return {
      "petrolPumpId": petrolPumpId,
      "leaveType": isHalfDay ? 'HALF_DAY' : 'FULL_DAY',
      "startTime": _fromDateController.text,
      if (!isHalfDay) "endTime": _toDateController.text,
      "purpose": _purposeController.text,
      "userId": loginUserId,
    };
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _toDateController.dispose();
    _purposeController.dispose();
    selectedLeaveType = '';
    super.dispose();
  }
}


// class LeaveRequestBottomSheet extends ConsumerStatefulWidget {
//   const LeaveRequestBottomSheet({
//     super.key,
//     required this.selectedLeaveType,
//   });
//   final String selectedLeaveType;

//   @override
//   LeaveRequestBottomSheetState createState() => LeaveRequestBottomSheetState();
// }

// class LeaveRequestBottomSheetState
//     extends ConsumerState<LeaveRequestBottomSheet> {
//   final TextEditingController _fromDateController = TextEditingController();
//   final TextEditingController _toDateController = TextEditingController();
//   final TextEditingController _purposeController = TextEditingController();

//   String currentMonth = '';
//   String currentDate = '';
//   bool _isLoading = false;
//   String selectedLeaveType = '';
//   String? selectedHalfDay;
//   DateTime? selectedDate;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     selectedLeaveType = widget.selectedLeaveType;
//   }

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final leaveRequestState = ref.watch(shiftLeaveRequestProvider);

//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: const BoxDecoration(
//             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             color: Colors.white,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const DragIndicatorWidget(),
//                 const SizedBox(height: 20),
//                 if (selectedLeaveType.isEmpty)
//                   Text(
//                     "Leave Request",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w600,
//                       Constant.CONTAINER_SIZE_20,
//                     ),
//                   ),
//                 if (selectedLeaveType.isEmpty)
//                   SizedBox(height: Constant.SIZE_10),
//                 if (selectedLeaveType.isEmpty) _buildRadioOption("Full day"),
//                 if (selectedLeaveType.isEmpty) _buildRadioOption("Half a Day"),
//                 const SizedBox(height: 10),
//                 if (selectedLeaveType == "Full day") ...[
//                   Text(
//                     "Full Day Leave Request",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w600,
//                       Constant.CONTAINER_SIZE_20,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: CommonDateFieldWidget(
//                           header: "From*",
//                           controller: _fromDateController,
//                           onTaped: (label) {
//                             _selectDate("From*");
//                           },
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: CommonDateFieldWidget(
//                           header: "To*",
//                           controller: _toDateController,
//                           onTaped: (label) {
//                             _selectDate("To*");
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   CommonTextFieldWidget(
//                     header: "Purpose of leave*",
//                     placeholder: "Enter Text",
//                     errorText: leaveRequestState.purposeError,
//                     controller: _purposeController,
//                     onChanged: (value) => {
//                       ref.read(shiftLeaveRequestProvider).setPurpose(value),
//                     },
//                   ),
//                 ] else if (selectedLeaveType == "Half a Day") ...[
//                   Text(
//                     "Half a Day Leave Request",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w600,
//                       Constant.CONTAINER_SIZE_20,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Expanded(child: _buildHalfDayRadio("First Half")),
//                       Expanded(
//                         child: _buildHalfDayRadio("Second Half"),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   CommonDateFieldWidget(
//                     header: "Date*",
//                     controller: _fromDateController,
//                     onTaped: (label) {
//                       _selectDate("Date*");
//                     },
//                   ),
//                   const SizedBox(height: 10),
//                   CommonTextFieldWidget(
//                     header: "Purpose of leave*",
//                     placeholder: "Enter Text",
//                     errorText: leaveRequestState.purposeError,
//                     controller: _purposeController,
//                     onChanged: (value) => {
//                       ref.read(shiftLeaveRequestProvider).setPurpose(value),
//                     },
//                   ),
//                 ],
//                 const SizedBox(height: 10),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Constant.GREEN_PRIMARY,
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   onPressed: () async {
//                     if (selectedLeaveType != null &&
//                         selectedLeaveType.isNotEmpty &&
//                         _fromDateController.text != null &&
//                         _fromDateController.text.isNotEmpty &&
//                         _purposeController.text != null &&
//                         _purposeController.text.isNotEmpty) {
//                       setState(() {
//                         _isLoading = true;
//                       });
//                       try {
//                         final params = {
//                           'jsonData': getLeaveJsonData(),
//                           'url': NetworkUrl.shiftLeaveRequestUrl,
//                         };
//                         Utils.printLog("Json Params $params");

//                         final responseData = await ref
//                             .read(leaveShiftRequestProvider(params).future);

//                         if (responseData != null) {
//                           String? message =
//                               responseData.message?.isNotEmpty == true
//                                   ? responseData.message
//                                   : responseData.error;

//                           Utils.printLog("Final Message: $message");

//                           if (message != null && message.isNotEmpty) {
//                             WidgetsBinding.instance.addPostFrameCallback((_) {
//                               Utils.showToasts(
//                                   message, context, ToastGravity.CENTER);
//                             });
//                           }

//                           ref.invalidate(getShiftLitProvider);

//                           if (mounted) {
//                             setState(() {
//                               _isLoading = false;
//                             });
//                           }

//                           // ignore: use_build_context_synchronously
//                           NavUtil.onBackPressed(context);
//                         }
//                       } catch (e) {
//                         setState(() {
//                           _isLoading = false;
//                         });
//                         Utils.printLog(
//                             'Error in Deletion button onPressed: $e');
//                       }
//                     } else {
//                       Fluttertoast.showToast(
//                         msg: "Please select mandatory fields",
//                         toastLength: Toast.LENGTH_SHORT,
//                         gravity: ToastGravity.BOTTOM,
//                         backgroundColor: Colors.red,
//                         textColor: Colors.white,
//                       );
//                     }
//                   },
//                   child: Text("Submit",
//                       style: AppStyles.customTextStyle(
//                           context,
//                           Constant.WHITE_PRIMARY,
//                           FontWeight.w500,
//                           Constant.CONTAINER_SIZE_16)),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           Padding(
//             padding: EdgeInsets.only(
//               bottom: MediaQuery.of(context).viewInsets.bottom,
//             ),
//             child: SizedBox(height: 300, child: Center(child: ColorLoader3())),
//           ),
//       ],
//     );
//   }

//   Future<void> _selectDate(String label) async {
//     DateTime now = DateTime.now();

//     picker.DatePicker.showDatePicker(
//       context,
//       theme: const picker.DatePickerTheme(
//         containerHeight: 210.0,
//       ),
//       minTime: now.add(const Duration(days: 0)),
//       maxTime: DateTime(2100, 12, 31),
//       showTitleActions: true,
//       onConfirm: (date) {
//         print('Selected Date: $date');

//         String formattedDate = DateFormat('dd-MM-yyyy').format(date);

//         if (label == "From*") {
//           if (_toDateController.text.isNotEmpty) {
//             DateTime toDate =
//                 DateFormat('dd-MM-yyyy').parse(_toDateController.text);
//             if (date.isAfter(toDate)) {
//               Fluttertoast.showToast(
//                   msg: "From Date cannot be after To Date",
//                   backgroundColor: Colors.red);
//               return;
//             }
//           }
//           setState(() {
//             _fromDateController.text = formattedDate;
//           });
//         } else if (label == "To*") {
//           if (_fromDateController.text.isNotEmpty) {
//             DateTime fromDate =
//                 DateFormat('dd-MM-yyyy').parse(_fromDateController.text);
//             if (date.isBefore(fromDate)) {
//               Fluttertoast.showToast(
//                   msg: "To Date cannot be before From Date",
//                   backgroundColor: Colors.red);
//               return;
//             }
//           }
//           setState(() {
//             _toDateController.text = formattedDate;
//           });
//         } else if (label == "Date*") {
//           setState(() {
//             _fromDateController.text = formattedDate;
//           });
//         }
//       },
//       currentTime: now,
//       locale: picker.LocaleType.en,
//     );
//   }

//   Widget _buildRadioOption(String title) {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedLeaveType = title;
//         });
//       },
//       child: Row(
//         children: [
//           Radio<String>(
//             value: title,
//             groupValue: selectedLeaveType,
//             onChanged: (value) {
//               setState(() {
//                 selectedLeaveType = value!;
//               });
//             },
//           ),
//           Text(
//             title,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHalfDayRadio(String title) {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedHalfDay = title;
//         });
//       },
//       child: Row(
//         children: [
//           Radio<String>(
//             value: title,
//             groupValue: selectedHalfDay,
//             onChanged: (value) {
//               setState(() {
//                 selectedHalfDay = value!;
//               });
//             },
//           ),
//           Text(
//             title,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Map<String, dynamic> getLeaveJsonData() {
//     String modifiedLeaveType = '';
//     bool isFullDay = selectedHalfDay == null || selectedHalfDay!.isEmpty;

//     if (selectedHalfDay == "First Half" || selectedHalfDay == "Second Half") {
//       modifiedLeaveType = 'HALF_DAY';
//     } else {
//       modifiedLeaveType = 'FULL_DAY';
//     }

//     final data = {
//       "petrolPumpId": petrolPumpId,
//       "leaveType": modifiedLeaveType,
//       "startTime": _fromDateController.text,
//       if (isFullDay) "endTime": _toDateController.text,
//       "purpose": _purposeController.text,
//       "userId": loginUserId
//     };

//     return data;
//   }

//   @override
//   void dispose() {
//     _fromDateController.dispose();
//     _toDateController.dispose();
//     _purposeController.dispose();
//     selectedLeaveType = '';
//     super.dispose();
//   }
// }
