import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_notifier.dart';
import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
import 'package:efuelsoft/widgets/drag_indicator_widget.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class CreateAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
  final bool isEdit;
  final AdvanceSalaryList? selectedAdvanceSalaryData;

  const CreateAdvanceSalaryBottomSheet({
    super.key,
    required this.isEdit,
    this.selectedAdvanceSalaryData,
  });

  @override
  ConsumerState<CreateAdvanceSalaryBottomSheet> createState() =>
      _CreateAdvanceSalaryBottomSheetState();
}

class _CreateAdvanceSalaryBottomSheetState
    extends ConsumerState<CreateAdvanceSalaryBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _advanceAmountController =
      TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  int loginUserId = 0;
  int petrolPumpId = 0;
  int selectedAdvanceSalaryId = 0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();

    if (widget.isEdit && widget.selectedAdvanceSalaryData != null) {
      final data = widget.selectedAdvanceSalaryData!;
      selectedAdvanceSalaryId = data.id ?? 0;
      _fromDateController.text = data.requestedDate ?? '';
      _advanceAmountController.text = data.requestedAmount?.toString() ?? '';
      _purposeController.text = data.purpose ?? '';
    }
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _purposeController.dispose();
    _advanceAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaveState = ref.watch(shiftLeaveRequestProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildForm(context, leaveState),
        if (_isLoading) _buildLoader(context),
        _buildCloseButton(),
      ],
    );
  }

  Widget _buildForm(BuildContext context, ShiftLeaveRequestState leaveState) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        color: Colors.white,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const DragIndicatorWidget(),
            const SizedBox(height: 20),
            Text(
              widget.isEdit ? "Update Advance Salary" : "Create Advance Salary",
              style: AppStyles.customTextStyle(
                  context, Constant.BLACK_PRIMARY, FontWeight.w600, 20),
            ),
            const SizedBox(height: 16),
            _buildInputFields(leaveState),
            const SizedBox(height: 16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputFields(ShiftLeaveRequestState leaveState) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CommonDateFieldWidget(
                header: "From Date*",
                controller: _fromDateController,
                errorText: null,
                onTaped: (_) => _selectDate(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Advance Amount Request*",
                placeholder: "Enter Amount",
                errorText: leaveState.advanceAmountError,
                controller: _advanceAmountController,
                onChanged: (value) =>
                    ref.read(shiftLeaveRequestProvider).setAdvanceAmount(value),
                isNumberEnable: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CommonTextFieldWidget(
          header: "Purpose*",
          placeholder: "Enter Purpose",
          errorText: leaveState.purposeError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(shiftLeaveRequestProvider).setPurpose(value),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.outlineButtonStyle(),
            child: Text("Cancel",
                style: AppStyles.customTextStyle(
                    context, Constant.GREEN_PRIMARY, FontWeight.w500, 16)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertBoxButtonStyle(),
            onPressed: _validateAndSubmit,
            child: Text(
              widget.isEdit ? "Update" : "Submit",
              style: AppStyles.customTextStyle(
                  context, Constant.WHITE_PRIMARY, FontWeight.w500, 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoader(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(height: 300, child: Center(child: ColorLoader3())),
    );
  }

  Widget _buildCloseButton() {
    return Positioned(
      top: -50,
      right: 12,
      child: GestureDetector(
        onTap: () {
          Utils.printLog("Close button clicked");
          _fromDateController.clear();
          _purposeController.clear();
          _advanceAmountController.clear();
          Navigator.of(context, rootNavigator: true).pop();
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
          ),
          child: const Icon(Icons.close, size: 24, color: Colors.black),
        ),
      ),
    );
  }

  void _selectDate() {
    final now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210),
      onConfirm: (date) {
        setState(() {
          _fromDateController.text = DateFormat('dd-MM-yyyy').format(date);
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  void _validateAndSubmit() {
    if (_fromDateController.text.isEmpty || _purposeController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select mandatory fields",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    FocusScope.of(context).unfocus();

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Submission?",
      message:
          "Do you want to submit this data? Make sure all fields are filled accurately before proceeding.",
      onConfirm: _submitForm,
    );
  }

  Future<void> _submitForm() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonData': _buildRequestPayload(),
        'advanceSalaryId': selectedAdvanceSalaryId,
        'url': widget.isEdit
            ? NetworkUrl.updateAdvancesalaryUrl
            : NetworkUrl.createAdvancesalaryUrl,
      };

      final response = widget.isEdit
          ? await ref.read(updateAdvanceSalaryProvider(params).future)
          : await ref.read(createAdvanceSalaryProvider(params).future);

      if (!mounted) return;

      setState(() => _isLoading = false);
      ref.invalidate(getAdvanceSalaryListProvider);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;
      if (message != null && message.isNotEmpty) {
        Utils.showToasts(message, context, ToastGravity.CENTER);
      }

      NavUtil.onBackPressed(context);
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog('Error during submit: $e');
    }
  }

  Map<String, dynamic> _buildRequestPayload() {
    return {
      "requestedDate": _fromDateController.text,
      "purpose": _purposeController.text,
      "requestedAmount": _advanceAmountController.text,
      "userId": widget.selectedAdvanceSalaryData?.userId,
    };
  }
}


// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
// import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
//     as picker;

// class CreateAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
//   const CreateAdvanceSalaryBottomSheet(
//       {super.key, required this.isEdit, this.selectedAdvanceSalaryData});

//   final bool isEdit;
//   final AdvanceSalaryListModel? selectedAdvanceSalaryData;

//   @override
//   _CreateAdvanceSalaryBottomSheetState createState() =>
//       _CreateAdvanceSalaryBottomSheetState();
// }

// class _CreateAdvanceSalaryBottomSheetState
//     extends ConsumerState<CreateAdvanceSalaryBottomSheet> {
//   final TextEditingController _fromDateController = TextEditingController();
//   final TextEditingController _advanceAmountController =
//       TextEditingController();
//   final TextEditingController _purposeController = TextEditingController();

//   String currentMonth = '';
//   String currentDate = '';
//   bool _isLoading = false;
//   String? selectedHalfDay;
//   DateTime? selectedDate;

//   int selectedAdvanceSalaryId = 0;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     if (widget.isEdit) {
//       selectedAdvanceSalaryId = widget.selectedAdvanceSalaryData!.id ?? 0;
//       _fromDateController.text =
//           widget.selectedAdvanceSalaryData!.requestedDate ?? "";
//       _advanceAmountController.text =
//           widget.selectedAdvanceSalaryData!.requestedAmount.toString() ?? "";
//       _purposeController.text = widget.selectedAdvanceSalaryData!.purpose ?? "";
//     }
//   }

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
//     final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');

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
//           padding: const EdgeInsets.all(10),
//           decoration: const BoxDecoration(
//             borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             color: Colors.white,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 50,
//                     height: 5,
//                     decoration: BoxDecoration(
//                       color: Colors.grey,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Text(
//                   widget.isEdit
//                       ? "Update Advance Salary"
//                       : "Create Advance Salary",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w600,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: CommonDateFieldWidget(
//                         header: "From Date*",
//                         controller: _fromDateController,
//                         errorText: null,
//                         onTaped: (label) {
//                           _selectDate("From Date");
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         header: "Advance Amount Request*",
//                         placeholder: "Enter Number*",
//                         errorText: leaveRequestState.advanceAmountError,
//                         controller: _advanceAmountController,
//                         onChanged: (value) => ref
//                             .read(shiftLeaveRequestProvider)
//                             .setAdvanceAmount(value),
//                         isNumberEnable: true,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Purpose*",
//                     placeholder: "Enter Number*",
//                     errorText: leaveRequestState.purposeError,
//                     controller: _purposeController,
//                     onChanged: (value) =>
//                         ref.read(shiftLeaveRequestProvider).setPurpose(value),
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () {
//                           NavUtil.onBackPressed(context);
//                         },
//                         style: AppStyles.outlineButtonStyle(),
//                         child: Text(
//                           'Cancel',
//                           style: AppStyles.customTextStyle(context,
//                               Constant.GREEN_PRIMARY, FontWeight.w500, 16),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: ElevatedButton(
//                         style: AppStyles.alertBoxButtonStyle(),
//                         onPressed: () async {
//                           if (_fromDateController.text != null &&
//                               _fromDateController.text.isNotEmpty &&
//                               _purposeController.text != null &&
//                               _purposeController.text.isNotEmpty) {
//                             FocusScope.of(context).unfocus();
//                             await Utils.showCustomDialogueBox(
//                                 context: context,
//                                 title: "Confirm Submission?",
//                                 message:
//                                     "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
//                                 onConfirm: () async {
//                                   FocusScope.of(context).unfocus();

//                                   setState(() {
//                                     _isLoading = true;
//                                   });
//                                   try {
//                                     final params = {
//                                       'jsonData': getLeaveJsonData(),
//                                       'advanceSalaryId':
//                                           selectedAdvanceSalaryId,
//                                       'url': widget.isEdit
//                                           ? NetworkUrl.updateAdvancesalaryUrl
//                                           : NetworkUrl.createAdvancesalaryUrl,
//                                     };
//                                     Utils.printLog("Json Params $params");

//                                     final SuccessErrorMessageModel responseData;

//                                     if (widget.isEdit) {
//                                       responseData = await ref.read(
//                                           updateAdvanceSalaryProvider(params)
//                                               .future);
//                                     } else {
//                                       responseData = await ref.read(
//                                           createAdvanceSalaryProvider(params)
//                                               .future);
//                                     }

//                                     if (responseData != null) {
//                                       String? message =
//                                           responseData.message?.isNotEmpty ==
//                                                   true
//                                               ? responseData.message
//                                               : responseData.error;

//                                       Utils.printLog("Final Message: $message");

//                                       ref.invalidate(
//                                           getAdvanceSalaryListProvider);

//                                       if (message != null &&
//                                           message.isNotEmpty) {
//                                         WidgetsBinding.instance
//                                             .addPostFrameCallback((_) {
//                                           Utils.showToasts(message, context,
//                                               ToastGravity.CENTER);
//                                         });
//                                       }

//                                       // ref.invalidate(getShiftLitProvider);

//                                       if (mounted) {
//                                         setState(() {
//                                           _isLoading = false;
//                                         });
//                                       }

//                                       // ignore: use_build_context_synchronously
//                                       NavUtil.onBackPressed(context);
//                                     }
//                                   } catch (e) {
//                                     setState(() {
//                                       _isLoading = false;
//                                     });
//                                     Utils.printLog(
//                                         'Error in Deletion button onPressed: $e');
//                                   }
//                                 });
//                           } else {
//                             Fluttertoast.showToast(
//                               msg: "Please select mandatory fields",
//                               toastLength: Toast.LENGTH_SHORT,
//                               gravity: ToastGravity.BOTTOM,
//                               backgroundColor: Colors.red,
//                               textColor: Colors.white,
//                             );
//                           }
//                         },
//                         child: Text(widget.isEdit ? "Update" : "Submit",
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.WHITE_PRIMARY,
//                                 FontWeight.w500,
//                                 Constant.CONTAINER_SIZE_16)),
//                       ),
//                     ),
//                   ],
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
//         Positioned(
//           top: -50,
//           right: 12,
//           child: GestureDetector(
//             onTap: () {
//               Utils.printLog("Bottom cloase button clicked");
//               setState(() {
//                 _fromDateController.clear();
//                 _purposeController.clear();
//                 _advanceAmountController.clear();
//               });
//               Navigator.of(context, rootNavigator: true)
//                   .pop(); // Ensures closing the modal bottom sheet
//             },
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black26,
//                     blurRadius: 5,
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.close,
//                 size: 24,
//                 color: Colors.black,
//               ),
//             ),
//           ),
//         ),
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

//         setState(() {
//           _fromDateController.text = formattedDate;
//         });
//       },
//       currentTime: now,
//       locale: picker.LocaleType.en,
//     );
//   }

//   Map<String, dynamic> getLeaveJsonData() {
//     final data = {
//       "requestedDate": _fromDateController.text,
//       "purpose": _purposeController.text,
//       "requestedAmount": _advanceAmountController.text,
//       "userId": widget.selectedAdvanceSalaryData?.userId
//     };

//     return data;
//   }

//   @override
//   void dispose() {
//     _fromDateController.dispose();
//     _purposeController.dispose();
//     super.dispose();
//   }
// }
