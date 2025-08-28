import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_notifier.dart';
import 'package:efuelsoft/provider/ShiftLeaveRequestProvider/shift_leave_request_provider.dart';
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

  int selectedAdvanceSalaryId = 0;
  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    if (widget.isEdit && widget.selectedAdvanceSalaryData != null) {
      final data = widget.selectedAdvanceSalaryData!;
      selectedAdvanceSalaryId = data.id ?? 0;
      _fromDateController.text = data.requestedDate ?? '';
      _advanceAmountController.text = data.requestedAmount?.toString() ?? '';
      _purposeController.text = data.purpose ?? '';
    }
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
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildForm(context, validationState),
        if (_isLoading) _buildLoader(context),
      ],
    );
  }

  Widget _buildForm(
      BuildContext context, CommonFieldsValidationNotifier leaveState) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        color: Constant.WHITE_PRIMARY,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            Text(
              widget.isEdit ? "Update Advance Salary" : "Create Advance Salary",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildInputFields(leaveState),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputFields(CommonFieldsValidationNotifier leaveState) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CommonDateFieldWidget(
                header: "From Date*",
                controller: _fromDateController,
                errorText: leaveState.firstFieldError,
                onTaped: (_) => _selectDate(),
              ),
            ),
            SizedBox(width: Constant.SIZE_08),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Advance Amount Request*",
                placeholder: "Enter Amount",
                errorText: leaveState.secondFieldError,
                controller: _advanceAmountController,
                onChanged: (value) => ref
                    .read(commonFormFieldsValidationProvider)
                    .setsecondField(value),
                isDecimalEnable: true,
                isLastField: true,
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.SIZE_10),
        CommonTextFieldWidget(
          header: "Purpose*",
          placeholder: "Enter Purpose",
          errorText: leaveState.thirdFieldError,
          controller: _purposeController,
          onChanged: (value) =>
              ref.read(commonFormFieldsValidationProvider).setThirdField(value),
          isLastField: true,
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
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16)),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertBoxButtonStyle(),
            onPressed: _validateAndSubmit,
            child: Text(
              widget.isEdit ? "Update" : "Submit",
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoader(BuildContext context) {
    return Positioned.fill(
      // padding:
      //     EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        color: Constant.transparent,
        // height: Constant.CONTAINER_SIZE_300,
        child: Center(child: ColorLoader3()),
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
        ref
            .watch(commonFormFieldsValidationProvider.notifier)
            .setfirstField(_fromDateController.text);
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  void _validateAndSubmit() {
    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateThreeFields(
          context,
          _fromDateController.text,
          _advanceAmountController.text,
          _purposeController.text,
        );
    if (!isValid) {
      Utils.showToasts(
          "Please select mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    FocusScope.of(context).requestFocus(FocusNode());

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATION
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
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
    }
  }

  Map<String, dynamic> _buildRequestPayload() {
    return {
      "requestedDate": _fromDateController.text,
      "purpose": _purposeController.text,
      "requestedAmount": _advanceAmountController.text,
      "userId": loginUserId,
      "petrolPumpId": petrolPumpId
    };
  }
}
