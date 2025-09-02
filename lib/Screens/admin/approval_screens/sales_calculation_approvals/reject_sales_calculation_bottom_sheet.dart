import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';

class RejectSalesCalculationBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? data;

  const RejectSalesCalculationBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<RejectSalesCalculationBottomSheet> createState() =>
      _RejectSalesCalculationBottomSheetState();
}

class _RejectSalesCalculationBottomSheetState
    extends ConsumerState<RejectSalesCalculationBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  String salesId = "0";
  int loginUserId = 0;

  @override
  void initState() {
    super.initState();
    salesId = widget.data ?? "0";
    fetchLoginUserDetails();
  }

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    // final validationState = ref.watch(addExpensesProvider);
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                const SizedBox(height: 16),
                _buildHeader(context),
                const SizedBox(height: 8),
                _buildDescription(context),
                const SizedBox(height: 16),
                _buildRemarksField(validationState),
                const SizedBox(height: 16),
                _buildActionButtons(),
                const SizedBox(height: 16),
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
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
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
        FontWeight.w400,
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
      isLastField: true,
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
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.RED_PRIMARY,
              minimumSize: Size(double.infinity, Constant.CONTAINER_SIZE_50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
            ),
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
        "partUrl":
            "${NetworkUrl.approveOrRejectSalesCalculationUrl}?salesCalculationId=$salesId&isApproved=false&petrolPumpId=$petrolPumpId&approvedById=$loginUserId&remarks=$remarks",
      };

      Utils.printLog("Json Params $params");
      final response = await ref.read(postApiThroughUrlProvider(params).future);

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
        ref.invalidate(getSalesCalculationApprovalProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Error rejecting approval: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Future<void> _handleReject() async {
  //   FocusScope.of(context).requestFocus(FocusNode());

  //   final isValid = ref
  //       .read(addExpensesProvider.notifier)
  //       .validateCertificates(context, _remarksController.text);

  //   if (!isValid) {
  //     Utils.showToasts("Please enter remarks", context, ToastGravity.CENTER);
  //     return;
  //   }

  //   final isConnected =
  //       await ref.read(networkProvider.notifier).isNetworkAvailable();
  //   if (!isConnected) {
  //     Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
  //     return;
  //   }

  //   setState(() => _isLoading = true);

  //   final params = {
  //     "partUrl":
  //         "${NetworkUrl.approveOrRejectSalesCalculationUrl}?salesCalculationId=$salesId&isApproved=false&petrolPumpId=$petrolPumpId&approvedById=$loginUserId&remarks=${_remarksController.text}",
  //   };

  //   try {
  //     final response = await ref.read(postApiThroughUrlProvider(params).future);
  //     if (response != null) {
  //       // ignore: use_build_context_synchronously
  //       Utils.showToasts(response.message!, context, ToastGravity.CENTER);
  //       ref.invalidate(getSalesCalculationApprovalProvider);
  //       // ignore: use_build_context_synchronously
  //       NavUtil.onBackPressed(context);
  //     }
  //   } catch (e) {
  //     Utils.printLog("Error during rejection: $e");
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }
}
