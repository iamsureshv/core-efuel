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

  @override
  Widget build(BuildContext context) {
    final fuelData = widget.data;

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
                Text(
                  "Leave Request",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                SizedBox(height: Constant.SIZE_05),
                _buildInfoRow(
                  context,
                  label: "Manager Name",
                  value: fuelData?.status ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: StringsUtil.FROM,
                  value: fuelData?.price.toString() ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: StringsUtil.TO,
                  value: fuelData?.price.toString() ?? '',
                ),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: StringsUtil.PURPOSE_OF_LEAVE,
                  value: fuelData?.remark ?? '',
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
    return Row(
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              minimumSize: Size(
                double.infinity,
                Constant.CONTAINER_SIZE_50,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
            ),
            onPressed: _isLoading ? null : () => _handleApproval(context),
            child: Text(
              StringsUtil.APPROVED_TEXT,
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
      "partUrl":
          "${NetworkUrl.approveOrRejectFuelUrl}?id=${fuelData.id}&status=Approved",
    };

    try {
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
