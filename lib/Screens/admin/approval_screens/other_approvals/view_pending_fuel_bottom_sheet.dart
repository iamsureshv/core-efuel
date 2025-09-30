import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/reject_fuel_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingFuelBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final FuelApprovalModel? data;

  const ViewPendingFuelBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingFuelBottomSheet> createState() =>
      _ViewPendingFuelBottomSheetState();
}

class _ViewPendingFuelBottomSheetState
    extends ConsumerState<ViewPendingFuelBottomSheet> {
  bool _isLoading = false;
  FuelApprovalModel? fuel;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final fuelData = widget.data;
    if (fuelData != null) {
      fuel = fuelData;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16)
              .copyWith(top: Constant.SIZE_10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${fuel?.fuelType ?? ""} Fuel Price Changes",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildInfoRow(
                  context,
                  label: "Manager Name",
                  value: fuel?.createdBy ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: "Date",
                  value: fuel?.date ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: "Before Fuel Price",
                  value: fuel?.price.toString() ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: "After Fuel Price",
                  value: fuel?.price.toString() ?? '',
                ),
                const DividerWidget(),
                Text(
                  "Description",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(height: Constant.SIZE_05),
                Text(
                  fuel?.remark ?? '',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
                _buildActionButtons(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: Constant.CONTAINER_SIZE_320,
            child: Center(child: ColorLoader3()),
          )
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context,
      {required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Text(
            value,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Reject Button
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              NavUtil.onBackPressed(context);
              Utils.showAnimatedBottomDialog(
                context: context,
                header: "",
                child: RejectFuelBottomSheet(
                  header: "",
                  data: widget.data,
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
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),

        // Approve Button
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
                      onConfirm: () => _handleApproval(context),
                    );
                  },
            // onPressed: _isLoading ? null : () => _handleApproval(context),
            child: Text(
              StringsUtil.APPROVE_TEXT,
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

  Future<void> _handleApproval(BuildContext context) async {
    final fuelData = widget.data;
    if (fuelData == null) return;

    setState(() => _isLoading = true);

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();

    if (!isConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      setState(() => _isLoading = false);
      return;
    }

    final params = {
      "url":
          "${NetworkUrl.approveOrRejectFuelUrl}?id=${fuelData.id}&status=Approved",
    };

    try {
      final response = await ref.read(updateTransactionProvider(params).future);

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
        ref.invalidate(getApprovalListProvider);

        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog('Error approving fuel request: $e');
      setState(() => _isLoading = false);
    }
  }
}
