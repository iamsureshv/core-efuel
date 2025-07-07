import 'package:efuelsoft/Screens/admin/approval_screens/expanses_approvals/reject_expanse_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingExpanseBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ExpenseData? data;

  const ViewPendingExpanseBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingExpanseBottomSheet> createState() =>
      _ViewPendingExpanseBottomSheetState();
}

class _ViewPendingExpanseBottomSheetState
    extends ConsumerState<ViewPendingExpanseBottomSheet> {
  bool _isLoading = false;

  Future<void> _approvePayment() async {
    if (widget.data?.id == null) return;

    setState(() => _isLoading = true);

    final networkAvailable =
        await ref.read(networkProvider.notifier).isNetworkAvailable();

    if (!networkAvailable) {
      Utils.showToasts(
          StringsUtil.NO_CONNECTION_TEXT,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);
      setState(() => _isLoading = false);
      return;
    }

    final id = widget.data!.id;

    final params = {
      "partUrl":
          "${NetworkUrl.approveOrRejectExpanseUrl}?expenseId=$id&action=Approved&approverId=1",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error ?? StringsUtil.SOMETHING_WENT_WRONG;

      // ignore: use_build_context_synchronously
      Utils.showToasts(message!, context, ToastGravity.CENTER);
      ref.invalidate(getCreditPaymentApprovalListProvider);
      // ignore: use_build_context_synchronously
      NavUtil.onBackPressed(context);
    } catch (e) {
      Utils.printLog('Approval error: $e');
      Utils.showToasts(
        'Approval failed.',
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildInfo(String title, String? value, BuildContext context,
      {bool isBold = false, double size = 16}) {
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
          value ?? "-",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            isBold ? Constant.FONT_WEIGHT_600 : Constant.FONT_WEIGHT_500,
            size,
          ),
        ),
        const DividerWidget(),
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
              vertical: Constant.CONTAINER_SIZE_10),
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
                const DividerWidget(),
                _buildInfo(
                    "Amount", "₹ ${data?.amount?.toStringAsFixed(2)}", context,
                    isBold: true, size: Constant.CONTAINER_SIZE_28),
                if (data?.managerName != null)
                  _buildInfo("Manager Name", data?.managerName, context),
                _buildInfo("Date", data?.expenseDate, context),
                _buildInfo("Description", data?.description, context),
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
                            child: RejectExpanseBottomSheet(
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
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize:
                              Size(double.infinity, Constant.CONTAINER_SIZE_50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                        onPressed: _isLoading ? null : _approvePayment,
                        child: Text(
                          StringsUtil.APPROVED_TEXT,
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
              color: Constant.BLACK_PRIMARY,
              child: Center(child: ColorLoader3()),
            ),
          ),
      ],
    );
  }
}
