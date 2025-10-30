import 'package:efuelsoft/Screens/admin/approval_screens/credit_and_payment_approvals/reject_credit_payment_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingCreditBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final PendingCreditPaymentList? data;

  const ViewPendingCreditBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingCreditBottomSheet> createState() =>
      _ViewPendingCreditBottomSheetState();
}

class _ViewPendingCreditBottomSheetState
    extends ConsumerState<ViewPendingCreditBottomSheet> {
  bool _isLoading = false;

  Future<void> _approvePayment() async {
    if (widget.data?.id == null) return;

    setState(() => _isLoading = true);

    try {
      final networkAvailable =
          await ref.read(networkProvider.notifier).isNetworkAvailable();

      if (!networkAvailable) {
        Utils.showToasts(
            StringsUtil.NO_CONNECTION_TEXT, context, ToastGravity.CENTER);
        return;
      }

      final params = {
        "partUrl":
            "${NetworkUrl.approveOrRejectCreditUrl}?paymentId=${widget.data!.id}&status=Approved",
      };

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

      if (statusCode == 200) {
        ref.invalidate(getCreditPaymentApprovalListProvider);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Approval error: $e');
      Utils.showToasts('Approval failed.', context, ToastGravity.CENTER);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildInfo(String title, String? value, BuildContext context,
      {bool isBold = false, double size = 16}) {
    final displayValue = (value == null || value.trim().isEmpty) ? "-" : value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_02),
        Text(
          displayValue,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            isBold ? Constant.FONT_WEIGHT_600 : Constant.FONT_WEIGHT_500,
            size,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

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
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24,
                  ),
                ),
                SizedBox(height: Constant.SIZE_05),
                if (data?.managerName != null)
                  Text(
                    data!.managerName!,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                if (data?.date != null)
                  Text(
                    Utils.toSlashDateFormat(data?.date ?? ""),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                const DividerWidget(),
                _buildInfo("Paid Amount",
                    "₹ ${data?.amount?.toStringAsFixed(2)}", context,
                    isBold: true, size: Constant.CONTAINER_SIZE_28),
                const DividerWidget(),
                _buildInfo("Payment Type", data?.paymentType, context),
                const DividerWidget(),
                _buildInfo(
                    "Transaction Number", data?.transactionNumber, context),
                const DividerWidget(),
                _buildInfo("Remark", data?.remark, context),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: RejectCreditPaymentBottomSheet(
                              header: "",
                              data: data,
                              isEdit: false,
                            ),
                          );
                        },
                        style: AppStyles.errorOutlineButtonStyle(),
                        child: Text(
                          StringsUtil.REJECT,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.RED_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16),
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
                                Utils.showCustomDialogueBox(
                                  context: context,
                                  title: "Confirm Approval",
                                  message:
                                      "Are you sure you want to approve this? This action cannot be undone.",
                                  onConfirm: () => _approvePayment(), // ✅ FIXED
                                );
                              },
                        child: Text(
                          StringsUtil.APPROVE_TEXT,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child:const Center(child: ColorLoader3()),
            ),
          ),
      ],
    );
  }
}
