import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class UpdateLeaveRequestBottomSheet extends ConsumerStatefulWidget {
  final String selectedLeaveType;
  final ViewLeaveAndPendingModel shiftList;

  const UpdateLeaveRequestBottomSheet({
    super.key,
    required this.selectedLeaveType,
    required this.shiftList,
  });

  @override
  ConsumerState<UpdateLeaveRequestBottomSheet> createState() =>
      _UpdateLeaveRequestBottomSheetState();
}

class _UpdateLeaveRequestBottomSheetState
    extends ConsumerState<UpdateLeaveRequestBottomSheet> {
  final _fromDateController = TextEditingController();
  final _toDateController = TextEditingController();
  final _purposeController = TextEditingController();

  bool _isLoading = false;
  String selectedLeaveType = '';
  String? selectedHalfDay;
  int loginUserId = 0;
  int leaveId = 0;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() async {
    selectedLeaveType = widget.selectedLeaveType;
    leaveId = widget.shiftList.leaveId ?? 0;

    final inputFormat = DateFormat("dd-MM-yyyy");

    _fromDateController.text =
        _parseDate(widget.shiftList.startTime, inputFormat);
    _toDateController.text = _parseDate(widget.shiftList.endTime, inputFormat);
    _purposeController.text = widget.shiftList.purpose ?? "";

    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    Utils.printLog("Login User ID: $loginUserId");

    if (mounted) setState(() {});
  }

  String _parseDate(String? date, DateFormat format) {
    if (date == null || date.isEmpty) return '';
    try {
      return format.format(format.parse(date));
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildSheet(context),
        if (_isLoading) _buildLoader(context),
      ],
    );
  }

  Widget _buildSheet(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        color: Colors.white,
      ),
      child: SingleChildScrollView(
        child: Column(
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
            if (selectedLeaveType == "Full day") _buildFullDayUI(),
            if (selectedLeaveType == "Half a Day") _buildHalfDayUI(),
            const SizedBox(height: 10),
            _buildSubmitButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String title) => Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      );

  Widget _buildFullDayUI() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle("Full Day Leave Request"),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CommonDateFieldWidget(
                  header: "From Date*",
                  controller: _fromDateController,
                  onTaped: (_) => _selectDate("From Date"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonDateFieldWidget(
                  header: "To Date",
                  controller: _toDateController,
                  onTaped: (_) => _selectDate("To Date"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CommonTextFieldWidget(
            header: "Purpose of leave*",
            placeholder: "Enter Text",
            // errorText: leaveRequestState.purposeError,
            controller: _purposeController,
            // onChanged: (value) =>
            //     ref.read(shiftLeaveRequestProvider).setPurpose(value),
          ),
          // _buildTextField("Purpose of leave"),
        ],
      );

  Widget _buildHalfDayUI() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle("Half a Day Leave Request"),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildHalfDayRadio("First Half")),
              Expanded(child: _buildHalfDayRadio("Second Half")),
            ],
          ),
          const SizedBox(height: 10),
          CommonDateFieldWidget(
            header: "Date",
            controller: _fromDateController,
            onTaped: (_) => _selectDate("Date"),
          ),
          // _buildDateField("Date", _fromDateController),
          const SizedBox(height: 10),
          CommonTextFieldWidget(
            header: "Purpose of leave*",
            placeholder: "Enter Text",
            // errorText: leaveRequestState.purposeError,
            controller: _purposeController,
            // onChanged: (value) =>
            //     ref.read(shiftLeaveRequestProvider).setPurpose(value),
          ),
          // _buildTextField("Purpose of leave"),
        ],
      );

  Widget _buildRadioOption(String title) => Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedLeaveType,
            onChanged: (value) {
              if (value == null) return;
              setState(() => selectedLeaveType = value);
            },
          ),
          Text(title, style: _radioTextStyle()),
        ],
      );

  Widget _buildHalfDayRadio(String title) => Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedHalfDay,
            onChanged: (value) {
              if (value == null) return;
              setState(() => selectedHalfDay = value);
            },
          ),
          Text(title, style: _radioTextStyle()),
        ],
      );

  TextStyle _radioTextStyle() => AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w500,
        Constant.CONTAINER_SIZE_16,
      );
  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            selectedLeaveType.isEmpty ? Colors.grey : Constant.GREEN_PRIMARY,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: _handleSubmit,
      child: Text(
        "Update",
        style: AppStyles.customTextStyle(
          context,
          Constant.WHITE_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (selectedLeaveType.isEmpty ||
        _fromDateController.text.isEmpty ||
        _purposeController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please select mandatory fields",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonData': _getLeaveJsonData(),
        'url': "${NetworkUrl.updateLeaveRequestUrl}?leaveId=$leaveId",
      };

      Utils.printLog("Submitting: $params");

      final responseData =
          await ref.read(updateLeaveRequestProvider(params).future);

      final message = responseData.message?.isNotEmpty == true
          ? responseData.message
          : responseData.error;

      if (message != null && message.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => Utils.showToasts(message, context, ToastGravity.CENTER),
        );
      }

      ref.invalidate(getShiftLitProvider);
      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Update Error: $e');
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _getLeaveJsonData() {
    final isHalfDay = selectedLeaveType == "Half a Day";
    return {
      "leaveType": isHalfDay ? 'HALF_DAY' : 'FULL_DAY',
      "startTime": _fromDateController.text,
      if (!isHalfDay) "endTime": _toDateController.text,
      "purpose": _purposeController.text,
      "userId": loginUserId,
    };
  }

  Future<void> _selectDate(String label) async {
    final now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      minTime: now,
      maxTime: DateTime(2100),
      showTitleActions: true,
      onConfirm: (date) {
        final formatted = DateFormat('dd-MM-yyyy').format(date);
        setState(() {
          if (label.contains("From") || label == "Date") {
            _fromDateController.text = formatted;
          } else if (label.contains("To")) {
            _toDateController.text = formatted;
          }
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Widget _buildLoader(BuildContext context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: Constant.CONTAINER_SIZE_330,
          child: Center(child: ColorLoader3()),
        ),
      );
}
