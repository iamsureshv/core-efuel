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
    if (widget.selectedLeaveType == "Full day") {
      selectedLeaveType = widget.selectedLeaveType;
    } else if (widget.selectedLeaveType == "First Half") {
      selectedLeaveType = StringsUtil.HALF_A_DAY;
      selectedHalfDay = StringsUtil.FIRST_HALF;
    } else if (widget.selectedLeaveType == "Second Half") {
      selectedLeaveType = StringsUtil.HALF_A_DAY;
      selectedHalfDay = StringsUtil.SECOND_HALF;
    }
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
    return DateFormat(StringsUtil.SERVER_DATE_FORMAT)
        .format(DateFormat(StringsUtil.SERVER_DATE_FORMAT).parse(dateStr));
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
                  color: Constant.transparent, child: const ColorLoader3())),
      ],
    );
  }

  Widget _buildForm(
      BuildContext context, CommonFieldsValidationNotifier validationState) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        color: Constant.WHITE_PRIMARY,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            if (selectedLeaveType.isEmpty) ...[
              _buildTitle(StringsUtil.LEAVE_REQUEST),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildRadioOption(StringsUtil.FULL_DAY),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildRadioOption(StringsUtil.HALF_A_DAY),
            ],
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            if (selectedLeaveType == StringsUtil.FULL_DAY)
              ..._buildFullDayFields(validationState),
            if (selectedLeaveType == StringsUtil.HALF_A_DAY)
              ..._buildHalfDayFields(validationState),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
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
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      );

  List<Widget> _buildFullDayFields(
          CommonFieldsValidationNotifier validationState) =>
      [
        _buildTitle(widget.isEdit
            ? StringsUtil.EDIT_FULL_DAY_REQUEST
            : StringsUtil.FULL_DAY_LEAVE_REQUEST),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Row(
          children: [
            Expanded(
              child: CommonDateFieldWidget(
                header: "${StringsUtil.FROM}*",
                controller: _fromDateController,
                errorText: validationState.firstFieldError,
                onTaped: (_) => _selectDate("${StringsUtil.FROM}*"),
              ),
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
              child: CommonDateFieldWidget(
                header: "${StringsUtil.TO}*",
                controller: _toDateController,
                errorText: validationState.secondFieldError,
                onTaped: (_) => _selectDate("${StringsUtil.TO}*"),
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        CommonTextFieldWidget(
          maxLength: Constant.MAX_LENGTH_500,
          maxLines: Constant.MAX_LINE_5,
          header: "${StringsUtil.PURPOSE_OF_LEAVE}*",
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
        _buildTitle("${StringsUtil.HALF_A_DAY} ${StringsUtil.LEAVE_REQUEST}"),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        Row(
          children: [
            Expanded(child: _buildHalfDayRadio(StringsUtil.FIRST_HALF)),
            Expanded(child: _buildHalfDayRadio(StringsUtil.SECOND_HALF)),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        CommonDateFieldWidget(
          header: "${StringsUtil.DATE}*",
          controller: _fromDateController,
          errorText: validationState.secondFieldError,
          onTaped: (_) => _selectDate("${StringsUtil.DATE}*"),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        CommonTextFieldWidget(
          maxLength: Constant.MAX_LENGTH_500,
          maxLines: Constant.MAX_LINE_5,
          header: "${StringsUtil.PURPOSE_OF_LEAVE}*",
          placeholder: StringsUtil.ENTER_TEXT,
          errorText: validationState.thirdFieldError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(commonFormFieldsValidationProvider).setThirdField(value),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
      ];

  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Constant.GREEN_PRIMARY,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10)),
      ),
      onPressed: selectedLeaveType.isNotEmpty ? _handleSubmit : null,
      child: Text(
        widget.isEdit ? StringsUtil.UPDATE_TEXT : StringsUtil.SUBMIT_TEXT,
        style: AppStyles.customTextStyle(
          context,
          Constant.WHITE_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  void _handleSubmit() async {
    FocusScope.of(context).requestFocus(FocusNode());
    final isValid = selectedLeaveType == StringsUtil.FULL_DAY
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
      Utils.showToasts(StringsUtil.PLEASE_SELECT_MANDATORY_FIELD, context,
          ToastGravity.CENTER);
      return;
    }

    if (widget.isEdit && !_hasChanges()) {
      Utils.showToasts(
          StringsUtil.NO_CHANGES_DETECTED, context, ToastGravity.CENTER);
      return;
    }

    final action =
        widget.isEdit ? StringsUtil.UPDATE_TEXT : StringsUtil.SUBMIT_TEXT;
    final confirmationMessage = widget.isEdit
        ? StringsUtil.UPDATE_LEAVE_REQUEST_SUB_TEXT
        : StringsUtil.SUBMIT_LEAVE_REQUEST_SUB_TEXT;

    Utils.showCustomDialogueBox(
      context: context,
      title: "$action ${StringsUtil.LEAVE_REQUEST}",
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

          Utils.showToasts(message ?? StringsUtil.SOMETHING_WENT_WRONG, context,
              ToastGravity.CENTER);

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getShiftLitProvider);
            NavUtil.onBackPressed(context);
          }
        } catch (e) {
          setState(() => _isLoading = false);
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
      theme:
          picker.DatePickerTheme(containerHeight: Constant.CONTAINER_SIZE_210),
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        final formattedDate =
            DateFormat(StringsUtil.SERVER_DATE_FORMAT).format(date);
        if (label == "${StringsUtil.FROM}*") {
          if (_toDateController.text.isNotEmpty &&
              date.isAfter(DateFormat(StringsUtil.SERVER_DATE_FORMAT)
                  .parse(_toDateController.text))) {
            return Utils.showToasts(
                StringsUtil.FROMDATE_BEFORE_TODATE_VALIDATION,
                context,
                ToastGravity.BOTTOM);
          }
          _fromDateController.text = formattedDate;
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setfirstField(_fromDateController.text);
        } else if (label == "${StringsUtil.TO}*") {
          if (_fromDateController.text.isNotEmpty &&
              date.isBefore(DateFormat(StringsUtil.SERVER_DATE_FORMAT)
                  .parse(_fromDateController.text))) {
            return Utils.showToasts(
                StringsUtil.FROMDATE_BEFORE_TODATE_VALIDATION,
                context,
                ToastGravity.BOTTOM);
          }
          _toDateController.text = formattedDate;
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setsecondField(_toDateController.text);
        } else if (label == "${StringsUtil.DATE}*") {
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
            SizedBox(width: Constant.CONTAINER_SIZE_12),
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
            SizedBox(width: Constant.CONTAINER_SIZE_12),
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
    final isHalfDay = selectedHalfDay == StringsUtil.FIRST_HALF ||
        selectedHalfDay == StringsUtil.SECOND_HALF;
    var selectedHalfDayValue = '';
    if (selectedHalfDay == StringsUtil.FIRST_HALF) {
      selectedHalfDayValue = 'FIRST_HALF';
    } else if (selectedHalfDay == StringsUtil.SECOND_HALF) {
      selectedHalfDayValue = 'SECOND_HALF';
    }

    return {
      "petrolPumpId": petrolPumpId,
      "leaveType": isHalfDay ? selectedHalfDayValue : 'FULL_DAY',
      "startTime": _fromDateController.text,
      "endTime": isHalfDay ? _fromDateController.text : _toDateController.text,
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
