import 'package:efuelsoft/common/app_imports.dart';

class RejectedPendingApprovalBottomSheet extends ConsumerStatefulWidget {
  const RejectedPendingApprovalBottomSheet({super.key, required this.id});
  final int id;

  @override
  ConsumerState<RejectedPendingApprovalBottomSheet> createState() =>
      _RejectedPendingApprovalBottomSheetState();
}

class _RejectedPendingApprovalBottomSheetState
    extends ConsumerState<RejectedPendingApprovalBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  int loginUserId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() => loginUserId = userId);
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Constant.CONTAINER_SIZE_20),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  SizedBox(height: Constant.SIZE_08),
                  _buildDescription(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildRemarksField(context, validationState),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildActionButtons(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Positioned.fill(
                child: Container(
              color: Constant.transparent,
              child: ColorLoader3(),
            )),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          StringsUtil.CONFIRM_REJECTION,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION_DES,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        FontWeight.w400,
        Constant.CONTAINER_SIZE_16,
      ),
    );
  }

  Widget _buildRemarksField(BuildContext context, validationState) {
    return CommonTextFieldWidget(
      header: StringsUtil.REMARKS_TEXT,
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.firstFieldError,
      controller: _remarksController,
      onChanged: (value) {
        ref
            .read(commonFormFieldsValidationProvider.notifier)
            .setfirstField(value);
      },
      maxLength: 500,
      maxLines: 5,
      isLastField: true,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Cancel
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.outlineButtonStyle(),
            child: Text(
              StringsUtil.CANCEL_TEXT,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        // Reject
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertDeleteBoxButtonStyle(),
            onPressed: _isLoading
                ? null
                : () {
                    final isValid = ref
                        .read(commonFormFieldsValidationProvider.notifier)
                        .validateSingleFiels(context, _remarksController.text);

                    if (!isValid) {
                      Utils.showToasts(
                          "Please enter remarks", context, ToastGravity.CENTER);
                      return;
                    }
                    Utils.showCustomDialogueBox(
                      context: context,
                      isRemove: true,
                      isReject: true,
                      title: "Confirm  Rejection",
                      message:
                          "Are you sure want to reject the request? This action cannot be undone.",
                      onConfirm: () => _handleRejection(context),
                    );
                  },
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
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
                color: Constant.BLACK_PRIMARY,
                blurRadius: Constant.SIZE_05,
              ),
            ],
          ),
          child: Icon(
            Icons.close,
            size: Constant.CONTAINER_SIZE_24,
            color: Constant.BLACK_PRIMARY,
          ),
        ),
      ),
    );
  }

  Future<void> _handleRejection(BuildContext context) async {
    final remarks = _remarksController.text.trim();
    FocusScope.of(context).unfocus();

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
        'selectedId': widget.id,
        'userId': loginUserId,
        'status': "false",
        'remarks': remarks,
        'partUrl': NetworkUrl.approveAdvanceSalaryUrl
      };

      final response = await ref.read(approveAndLeaveProvider(params).future);

      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(
          message ?? "Something went wrong",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);

      setState(() => _isLoading = false);

      if (statusCode == 200) {
        ref.invalidate(getApprovalListProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Error rejecting approval: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
