import 'package:efuelsoft/Screens/admin/approval_screens/advance_salary_approvals/advances_salary_rejection_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewAdvanceSalaryApprovalBottomSheet extends ConsumerStatefulWidget {
  const ViewAdvanceSalaryApprovalBottomSheet(
      {super.key, required this.requestData});
  final AdvanceAndCreditListModel requestData;

  @override
  ViewAdvanceSalaryApprovalBottomSheetState createState() =>
      ViewAdvanceSalaryApprovalBottomSheetState();
}

class ViewAdvanceSalaryApprovalBottomSheetState
    extends ConsumerState<ViewAdvanceSalaryApprovalBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;

  int loginUserId = 0;
  bool isLoading = false;
  bool isModified = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildBottomSheetContent(context),
          if (_isLoading)
            SizedBox(
                height: Constant.CONTAINER_SIZE_350,
                child: Center(child: ColorLoader3())),
          _buildCloseButton(context),
        ],
      ),
    );
  }

  Widget _buildBottomSheetContent(BuildContext context) {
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
            SizedBox(height: Constant.SIZE_10),
            _buildTitle("Advance Salary"),
            SizedBox(height: Constant.SIZE_10),
            _buildLabelAndValue(
                "Advance Amount", widget.requestData.requestedAmount.toString(),
                highlight: true),
            const DividerWidget(),
            _buildLabelAndValue(
                "Employee Name", widget.requestData.requestedByUser ?? ""),
            const DividerWidget(),
            _buildLabelAndValue("Date",
                Utils.toSlashDateFormat(widget.requestData.createdDate ?? "")),
            const DividerWidget(),
            _buildLabelAndValue("Purpose of Advance",
                widget.requestData.requestedPurpose ?? ""),
            const DividerWidget(),
            _buildApprovalAmountField(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildActionButtons(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_24,
          ),
        ),
      ],
    );
  }

  Widget _buildLabelAndValue(String label, String value, {bool? highlight}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w400, Constant.CONTAINER_SIZE_14),
        ),
        SizedBox(height: Constant.SIZE_05),
        Row(
          children: [
            if (highlight == true)
              SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                  color: Constant.BLACK_PRIMARY,
                  height: Constant.CONTAINER_SIZE_20,
                  width: Constant.CONTAINER_SIZE_20),
            SizedBox(width: Constant.SIZE_04),
            Text(
              value,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                highlight == true
                    ? Constant.FONT_WEIGHT_600
                    : Constant.FONT_WEIGHT_500,
                highlight == true
                    ? Constant.CONTAINER_SIZE_28
                    : Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApprovalAmountField(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return CommonTextFieldWidget(
      header: "Approve Amount*",
      placeholder: StringsUtil.ENTER_NUMBER,
      errorText: validationState.firstFieldError,
      controller: _remarksController,
      onChanged: (value) {
        ref
            .read(commonFormFieldsValidationProvider.notifier)
            .setfirstField(value);
      },
      isDecimalEnable: true,
      isLastField: true,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              NavUtil.onBackPressed(context);
              _showRejectionBottomSheet(context);
            },
            style: AppStyles.errorOutlineButtonStyle(),
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(context, Constant.RED_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertBoxButtonStyle(),
            onPressed: _isLoading
                ? null
                : () {
                    final isValid = ref
                        .read(commonFormFieldsValidationProvider.notifier)
                        .validateSingleFiels(context, _remarksController.text);

                    if (!isValid) {
                      Utils.showToasts("Please enter approve amount", context,
                          ToastGravity.CENTER);
                      return;
                    }
                    Utils.showCustomDialogueBox(
                      context: context,
                      title: "Confirm Approval",
                      message:
                          "Are you sure you want to approve this? This action cannot be undone.",
                      onConfirm: () => _handleApproval(context),
                    );
                  },
            child: Text(
              StringsUtil.APPROVE_TEXT,
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Positioned(
      top: -Constant.CONTAINER_SIZE_50,
      right: Constant.CONTAINER_SIZE_12,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: EdgeInsets.all(Constant.SIZE_08),
          decoration: BoxDecoration(
            color: Constant.WHITE_PRIMARY,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Constant.BLACK_PRIMARY, blurRadius: Constant.SIZE_05),
            ],
          ),
          child: Icon(Icons.close,
              size: Constant.CONTAINER_SIZE_24, color: Constant.BLACK_PRIMARY),
        ),
      ),
    );
  }

  void _showRejectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_16)),
      ),
      builder: (context) {
        return AdvanceSalaryRejectionBottomSheet(
            requestData: widget.requestData);
      },
    );
  }

  Future<void> _handleApproval(context) async {
    final remarks = _remarksController.text.trim();

    if (remarks.isEmpty) {
      Utils.showToasts(
          "Please fill approve amount", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      setState(() => _isLoading = false);
      return;
    }

    try {
      final params = {
        'selectedId': widget.requestData.requestedId,
        'userId': loginUserId,
        'status': "true",
        'approvedAmount': remarks,
        'partUrl': NetworkUrl.approveAdvanceSalaryUrl
      };

      final response =
          await ref.read(approveAdvanceSalaryProvider(params).future);

      setState(() => _isLoading = false);

      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(
          message ?? StringsUtil.SOMETHING_WENT_WRONG,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);

      setState(() => _isLoading = false);

      if (statusCode == 200) {
        ref.invalidate(getCreditAndSalaryApprovalListProvider);
        // ref.invalidate(getAdvanceSalaryListProvider);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog('Approval Error: $e');
    }
  }
}
