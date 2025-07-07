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
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.CONTAINER_SIZE_10),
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
          SizedBox(
            height: Constant.CONTAINER_SIZE_230,
            child: Center(child: ColorLoader3()),
          )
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

  Widget _buildRemarksField(dynamic validationState) {
    return CommonTextFieldWidget(
      header: StringsUtil.REMARKS_TEXT,
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.descriptionError,
      controller: _remarksController,
      onChanged: (value) {
        ref.read(addExpensesProvider.notifier).setDescription(value);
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
        SizedBox(width: Constant.CONTAINER_SIZE_10),
        Expanded(
          child: ElevatedButton(
            onPressed: _handleReject,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.RED_PRIMARY,
              minimumSize: Size(double.infinity, Constant.CONTAINER_SIZE_50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
            ),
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
    final isValid = ref
        .read(addExpensesProvider.notifier)
        .validateCertificates(context, _remarksController.text);

    if (!isValid) {
      Utils.showToasts("Please enter remarks", context, ToastGravity.CENTER);
      return;
    }

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      return;
    }

    setState(() => _isLoading = true);

    final params = {
      "partUrl":
          "${NetworkUrl.approveOrRejectCreditUrl}?paymentId=$paymentId&status=Rejected&remark=${_remarksController.text}",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);
      if (response != null) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(response.message!, context, ToastGravity.CENTER);
        ref.invalidate(getCreditPaymentApprovalListProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog("Error during rejection: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
