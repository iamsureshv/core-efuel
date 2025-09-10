import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class LeaveRequestBottomSheet extends ConsumerStatefulWidget {
  const LeaveRequestBottomSheet(
      {super.key,
      required this.isEdit,
      this.leaveData,
      required this.selectedLeaveType});
  final String selectedLeaveType;
  final bool isEdit;
  final ViewLeaveAndPendingModel? leaveData;

  @override
  LeaveRequestBottomSheetState createState() => LeaveRequestBottomSheetState();
}

class LeaveRequestBottomSheetState
    extends ConsumerState<LeaveRequestBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  late String _initialStart;
  late String _initialEnd;
  late String _initialPurpose;
  late String _initialHalfDay;
  String selectedLeaveType = '';
  String selectedHalfDay = '';
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    selectedLeaveType = widget.selectedLeaveType;
    _initializeUserDetails();

    if (widget.isEdit && widget.leaveData != null) {
      final model = widget.leaveData!;
      _fromDateController.text = _parseDate(model.startTime);
      _toDateController.text = _parseDate(model.endTime);
      _purposeController.text = model.purpose ?? '';
      //  selectedHalfDay = model.leaveType == 'HALF_DAY' ? model.halfDay : '';

      // Store initial values for change detection
      _initialStart = _fromDateController.text;
      _initialEnd = _toDateController.text;
      _initialPurpose = _purposeController.text;
      _initialHalfDay = selectedHalfDay ?? '';
    }
  }

  String _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    return DateFormat('dd-MM-yyyy')
        .format(DateFormat('dd-MM-yyyy').parse(dateStr));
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
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildForm(context, validationState),
        if (_isLoading)
          Positioned.fill(
              child: Container(
                  color: Constant.transparent, child: ColorLoader3())),
      ],
    );
  }




  Widget _buildForm(
      BuildContext context, CommonFieldsValidationNotifier validationState) {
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
              const SizedBox(height: 16),
              _buildRadioOption("Full day"),
              const SizedBox(height: 16),
              _buildRadioOption("Half a Day"),
            ],
            const SizedBox(height: 10),
            if (selectedLeaveType == "Full day")
              ..._buildFullDayFields(validationState),
            if (selectedLeaveType == "Half a Day")
              ..._buildHalfDayFields(validationState),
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

  List<Widget> _buildFullDayFields(
          CommonFieldsValidationNotifier validationState) =>
      [
        _buildTitle(widget.isEdit? "Edit Full Day Leave Request": "Full Day Leave Request"),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonDateFieldWidget(
                header: "From*",
                controller: _fromDateController,
                errorText: validationState.firstFieldError,
                onTaped: (_) => _selectDate("From*"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonDateFieldWidget(
                header: "To*",
                controller: _toDateController,
                errorText: validationState.secondFieldError,
                onTaped: (_) => _selectDate("To*"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CommonTextFieldWidget(
          header: "Purpose of leave*",
          placeholder: StringsUtil.ENTER_TEXT,
          errorText: validationState.thirdFieldError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(commonFormFieldsValidationProvider).setThirdField(value),
        ),
      ];

  List<Widget> _buildHalfDayFields(
          CommonFieldsValidationNotifier validationState) =>
      [
        _buildTitle("Half a Day Leave Request"),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildHalfDayRadio("First Half")),
            Expanded(child: _buildHalfDayRadio("Second Half")),
          ],
        ),
        const SizedBox(height: 16),
        CommonDateFieldWidget(
          header: "Date*",
          controller: _fromDateController,
          errorText: validationState.secondFieldError,
          onTaped: (_) => _selectDate("Date*"),
        ),
        const SizedBox(height: 16),
        CommonTextFieldWidget(
          header: "Purpose of leave*",
          placeholder: StringsUtil.ENTER_TEXT,
          errorText: validationState.thirdFieldError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(commonFormFieldsValidationProvider).setThirdField(value),
        ),
        const SizedBox(height: 16),
      ];

  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Constant.GREEN_PRIMARY,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: selectedLeaveType.isNotEmpty ? _handleSubmit : null,
      child: Text(
        widget.isEdit ? "Update" : "Submit",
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
    final isValid = selectedLeaveType == "Full day"
        ? ref
            .read(commonFormFieldsValidationProvider.notifier)
            .validateThreeFields(
              context,
              _fromDateController.text,
              _toDateController.text,
              _purposeController.text,
            )
        : ref
            .read(commonFormFieldsValidationProvider.notifier)
            .validateThreeFields(
              context,
              selectedHalfDay,
              _fromDateController.text,
              _purposeController.text,
            );

    if (!isValid) {
      Utils.showToasts(
          "Please select mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    if (widget.isEdit && !_hasChanges()) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    final action = widget.isEdit ? "Update" : "Submit";
    final confirmationMessage = widget.isEdit
        ? "Are you sure you want to update the leave request?"
        : "Are you sure you want to submit the leave request?";

    Utils.showCustomDialogueBox(
      context: context,
      title: "$action Leave Request",
      message: confirmationMessage,
      onConfirm: () async {
        setState(() => _isLoading = true);
        final params = {
          'jsonData': getLeaveJsonData(),
          'url': widget.isEdit
              ? "${NetworkUrl.updateLeaveRequestUrl}?leaveId=${widget.leaveData?.leaveId ?? 0}"
              : NetworkUrl.shiftLeaveRequestUrl,
        };

        try {
          final response = widget.isEdit
              ? await ref.read(updateLeaveRequestProvider(params).future)
              : await ref.read(leaveShiftRequestProvider(params).future);

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          Utils.showToasts(
              message ?? "Something went wrong", context, ToastGravity.CENTER);

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getShiftLitProvider);
            NavUtil.onBackPressed(context);
          }
        } catch (e) {
          setState(() => _isLoading = false);
          Utils.printLog("Submit/Update error: $e");
        }
      },
    );
  }

  bool _hasChanges() {
    return _fromDateController.text != _initialStart ||
        _toDateController.text != _initialEnd ||
        _purposeController.text != _initialPurpose ||
        selectedHalfDay != _initialHalfDay;
  }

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
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setfirstField(_fromDateController.text);
        } else if (label == "To*") {
          if (_fromDateController.text.isNotEmpty &&
              date.isBefore(
                  DateFormat('dd-MM-yyyy').parse(_fromDateController.text))) {
            return Utils.showToasts("To Date cannot be before From Date",
                context, ToastGravity.BOTTOM);
          }
          _toDateController.text = formattedDate;
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setsecondField(_toDateController.text);
        } else if (label == "Date*") {
          _fromDateController.text = formattedDate;
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setsecondField(_fromDateController.text);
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
            CustomRadioButton(
              value: title,
              groupValue: selectedLeaveType ?? '',
              onChanged: (value) {
                setState(() => selectedLeaveType = value!);
              },
              borderWidth: 1.5,
              size: Constant.CONTAINER_SIZE_24,
              selectedColor: Constant.GREEN_PRIMARY,
              unselectedColor: Constant.BLACK_PRIMARY,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildHalfDayRadio(String title) => GestureDetector(
        onTap: () => setState(() => selectedHalfDay = title),
        child: Row(
          children: [
            CustomRadioButton(
              value: title,
              groupValue: selectedHalfDay ?? '',
              onChanged: (value) {
                setState(() => selectedHalfDay = value!);
              },
              borderWidth: 1.5,
              size: Constant.CONTAINER_SIZE_24,
              selectedColor: Constant.GREEN_PRIMARY,
              unselectedColor: Constant.BLACK_PRIMARY,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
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
