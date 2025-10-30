import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/get_audit_report_by_date_model.dart';

class AddNewAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final AuditReportData? auditData;

  const AddNewAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.auditData,
  });

  @override
  ConsumerState<AddNewAuditReportBottomSheet> createState() =>
      _AddNewAuditReportBottomSheetState();
}

class _AddNewAuditReportBottomSheetState
    extends ConsumerState<AddNewAuditReportBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  int auditId = 0;
  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isLoading = false;
  List<File> receiptImages = [];
  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  /// Initializes data for either Add or Edit mode
  Future<void> _initializeData() async {
    await _fetchLoginUserDetails();

    if (widget.isEdit && widget.auditData != null) {
      final auditData = widget.auditData!;
      auditId = auditData.id ?? 0;
      descriptionController.text = auditData.reportName ?? "";

      _initialValues = {
        "description": descriptionController.text,
      };
    }
  }

  /// Fetch user-related details from SharedPreferences
  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    if (mounted) {
      setState(() {
        loginUserId = userId;
        petrolPumpId = pumpId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        _buildContent(context, validationState),
        if (_isLoading) _buildLoader(),
      ],
    );
  }

  Widget _buildContent(BuildContext context, AddExpensesState validationState) {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildHeader(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildReportField(context, validationState),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            _buildSubmitButton(context),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildReportField(
      BuildContext context, AddExpensesState validationState) {
    return Row(
      children: [
        Expanded(
          child: CommonTextFieldWidget(
            header: "Report Name*",
            placeholder: StringsUtil.ENTER_TEXT,
            errorText: validationState.totalAmountError,
            controller: descriptionController,
            onChanged: (value) {
              ref.read(addExpensesProvider.notifier).setTotalAmount(value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: ElevatedButton(
              style: AppStyles.alertBoxButtonStyle(),
              onPressed: _handleSubmit,
              child: Text(
                widget.isEdit
                    ? StringsUtil.UPDATE_TEXT
                    : StringsUtil.SUBMIT_TEXT,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoader() {
    return Positioned.fill(
      child: Container(
        color: Constant.transparent,
        child: const Center(child: ColorLoader3()),
      ),
    );
  }

  /// Handles form submission
  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();

    bool hasChanges = !_areMapsEqual(
      _initialValues,
      {"description": descriptionController.text},
    );

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts(
          StringsUtil.NO_CHANGES_DETECTED, context, ToastGravity.CENTER);
      return;
    }

    bool isValid = ref
        .read(addExpensesProvider.notifier)
        .validateCertificates(context, descriptionController.text);

    if (!isValid) {
      Utils.showToasts(
        "Report name cannot be empty",
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title:  StringsUtil.CONFIRM_SUBMISSION,
      message: "Are you sure you want to add this custom report name?",
      onConfirm: () async => await _submitAuditReport(),
    );
  }

  /// Validates equality of two maps safely
  bool _areMapsEqual(Map<String, String> map1, Map<String, String> map2) {
    return const MapEquality().equals(map1, map2);
  }

  /// Sends API call for Add / Edit report
  Future<void> _submitAuditReport() async {
    if (receiptImages.isEmpty) {
      Utils.showToasts("Please upload report", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonData': _getAuditReportJson(),
        'url': widget.isEdit
            ? NetworkUrl.updateAuditReportsUrl
            : NetworkUrl.addNewAuditReportsUrl,
      };

      final SuccessErrorMessageModel responseData = widget.isEdit
          ? await ref.read(updatePutApiProvider(params).future)
          : await ref.read(createPostApiProvider(params).future);

      _handleApiResponse(responseData);
    } catch (e) {
      Utils.printLog("Error submitting audit report: $e");
      setState(() => _isLoading = false);
    }
  }

  /// Handles API response and updates UI
  void _handleApiResponse(SuccessErrorMessageModel? responseData) {
    if (responseData == null) {
      Utils.showToasts(
          "Unexpected error occurred", context, ToastGravity.CENTER);
      setState(() => _isLoading = false);
      return;
    }

    final message = responseData.message?.isNotEmpty == true
        ? responseData.message
        : responseData.error ?? "";

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Utils.showToasts(message!, context, ToastGravity.CENTER);
      setState(() => _isLoading = false);

      ref.invalidate(getAllAuditReportProvider);
      NavUtil.onBackPressed(context);
      if (widget.isEdit) NavUtil.onBackPressed(context);
    });
  }

  /// Generates JSON data for API request
  Map<String, dynamic> _getAuditReportJson() {
    final data = {
      "auditReportType": descriptionController.text.trim(),
      if (widget.isEdit) "id": auditId,
      if (!widget.isEdit) "petrolPumpId": petrolPumpId,
    };
    return data;
  }
}
