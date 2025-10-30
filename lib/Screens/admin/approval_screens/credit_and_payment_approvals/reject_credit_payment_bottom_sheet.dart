import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';

class RejectCreditPaymentBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final PendingCreditPaymentList? data;

  const RejectCreditPaymentBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<RejectCreditPaymentBottomSheet> createState() =>
      _RejectCreditPaymentBottomSheetState();
}

class _RejectCreditPaymentBottomSheetState
    extends ConsumerState<RejectCreditPaymentBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  late int paymentId;

  @override
  void initState() {
    super.initState();
    paymentId = widget.data?.id ?? 0;
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.SIZE_10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(context),
                SizedBox(height: Constant.SIZE_08),
                _buildDescription(context),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildRemarksField(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildActionButtons(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: const Center(child: ColorLoader3()),
            ),
          ),
      ],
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

  Widget _buildRemarksField(CommonFieldsValidationNotifier validationState) {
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
      maxLength: 200,
      maxLines: 3,
    );
  }

  Widget _buildActionButtons() {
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
            onPressed: _isLoading
                ? null
                : () {
                    final isValid = ref
                        .read(commonFormFieldsValidationProvider.notifier)
                        .validateSingleFiels(
                            context, _remarksController.text.trim());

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
                      onConfirm: () => _handleReject(),
                    );
                  },
            style: AppStyles.alertDeleteBoxButtonStyle(),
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

  Future<void> _handleReject() async {
    if (paymentId == 0) {
      Utils.showToasts("Invalid payment ID", context, ToastGravity.CENTER);
      return;
    }

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.showToasts(
          StringsUtil.NO_CONNECTION_TEXT,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    final params = {
      "partUrl":
          "${NetworkUrl.approveOrRejectCreditUrl}?paymentId=$paymentId&status=Rejected&remark=${_remarksController.text.trim()}",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(
        message ?? StringsUtil.SOMETHING_WENT_WRONG,
        context,
        ToastGravity.CENTER,
      );
      setState(() => _isLoading = false);

      if (statusCode == 200) {
        ref.invalidate(getCreditPaymentApprovalListProvider);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog("Error during rejection: $e");
      // ignore: use_build_context_synchronously
      Utils.showToasts("Rejection failed", context, ToastGravity.CENTER);
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
