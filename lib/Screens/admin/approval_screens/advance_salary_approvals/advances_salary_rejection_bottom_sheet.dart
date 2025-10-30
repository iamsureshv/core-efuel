import 'package:efuelsoft/common/app_imports.dart';

class AdvanceSalaryRejectionBottomSheet extends ConsumerStatefulWidget {
  const AdvanceSalaryRejectionBottomSheet({
    super.key,
    required this.requestData,
  });

  final AdvanceAndCreditListModel requestData;

  @override
  AdvanceSalaryRejectionBottomSheetState createState() =>
      AdvanceSalaryRejectionBottomSheetState();
}

class AdvanceSalaryRejectionBottomSheetState
    extends ConsumerState<AdvanceSalaryRejectionBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  int loginUserId = 0;
  bool isLoading = false;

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
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildBottomSheetContent(context, validationState),
          if (_isLoading)
            Positioned.fill(
                child: Container(
              color: Constant.transparent,
              child: const ColorLoader3(),
            )),
        ],
      ),
    );
  }

  Widget _buildBottomSheetContent(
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
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION_DES,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        Constant.FONT_WEIGHT_400,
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
      isNumberEnable: false,
      maxLength: 500,
      maxLines: 5,
      isLastField: true,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.outlineButtonStyle(),
            child: Text(
              StringsUtil.CANCEL_TEXT,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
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
                      title: "Confirm Rejection",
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
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleRejection(BuildContext context) async {
    final remarks = _remarksController.text.trim();
    FocusScope.of(context).requestFocus(FocusNode());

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
        'status': "false",
        'remarks': remarks,
        'partUrl': NetworkUrl.approveAdvanceSalaryUrl
      };

      Utils.printLog("Json Params $params");

      final response =
          await ref.read(approveAdvanceSalaryProvider(params).future);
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

        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Error rejecting approval: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
