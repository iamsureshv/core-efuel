import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/rejected_leave_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingApprovalBottomSheet extends ConsumerStatefulWidget {
  const ViewPendingApprovalBottomSheet({super.key, required this.leave});

  final dynamic leave;

  @override
  ConsumerState<ViewPendingApprovalBottomSheet> createState() =>
      _ViewPendingApprovalBottomSheetState();
}

class _ViewPendingApprovalBottomSheetState
    extends ConsumerState<ViewPendingApprovalBottomSheet> {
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
    Utils.printLog("Login User ID $userId");
    setState(() => loginUserId = userId);
  }

  @override
  Widget build(BuildContext context) {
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
                  const DragIndicatorWidget(),
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  _buildTitle(context),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildInfoRow(context, StringsUtil.EMPLOYEE_NAME,
                      widget.leave.employeeName ?? ""),
                  const DividerWidget(),
                  _buildInfoRow(context, StringsUtil.EMPLOYEE_TYPE,
                      Utils.formattedText(widget.leave.role ?? "")),
                  const DividerWidget(),
                  _buildInfoRow(context, StringsUtil.LEAVE_TYPE,
                      Utils.formattedText(widget.leave.type ?? "")),
                  const DividerWidget(),
                  _buildInfoRow(context, StringsUtil.FROM,
                      Utils.toSlashDateFormat(widget.leave.startTime ?? "")),
                  const DividerWidget(),
                  _buildInfoRow(context, StringsUtil.TO,
                      Utils.toSlashDateFormat(widget.leave.endTime ?? "")),
                  const DividerWidget(),
                  _buildInfoRow(context, StringsUtil.PURPOSE_OF_LEAVE,
                      widget.leave.purpose ?? ""),
                  SizedBox(height: Constant.CONTAINER_SIZE_15),
                  _buildActionButtons(context),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Positioned.fill(
                child: Container(
                    color: Constant.transparent, child: ColorLoader3())),
          _buildCloseButton(context),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      "Leave Request",
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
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
              _showRejectionBottomSheet(widget.leave.leaveId);
            },
            style: AppStyles.errorOutlineButtonStyle(),
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(
                  context, Constant.RED_PRIMARY, FontWeight.w500, 16),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        // Approve Button
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertBoxButtonStyle(),
            onPressed: _isLoading ? null : () => _approveLeave(context),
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

  void _showRejectionBottomSheet(int id) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_16),
        ),
      ),
      builder: (context) => RejectedPendingApprovalBottomSheet(id: id),
    );
  }

  Future<void> _approveLeave(BuildContext context) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Approval",
      message:
          "Are you sure you want to approve this? This action cannot be undone.",
      onConfirm: () async {
        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          setState(() => _isLoading = false);
          return;
        }
        setState(() => _isLoading = true);

        try {
          final params = {
            'selectedId': widget.leave.leaveId,
            'userId': loginUserId,
            'status': "true",
            'remarks': "",
            'partUrl': NetworkUrl.approveAdvanceSalaryUrl
          };

          Utils.printLog("Approving with params: $params");

          final response =
              await ref.read(approveAndLeaveProvider(params).future);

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
          Utils.printLog("Error approving leave: $e");
        } finally {
          setState(() => _isLoading = false);
        }
      },
    );
  }
}
