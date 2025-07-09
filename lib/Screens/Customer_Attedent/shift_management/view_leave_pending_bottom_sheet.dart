import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/update_leave_request_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewLeavePendingBottomSheet extends ConsumerStatefulWidget {
  const ViewLeavePendingBottomSheet({
    super.key,
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.shiftList,
  });

  final int id;
  final String startDate;
  final String endDate;
  final String status;
  final AttendancesModel shiftList;

  @override
  ConsumerState<ViewLeavePendingBottomSheet> createState() =>
      _ViewLeavePendingBottomSheetState();
}

class _ViewLeavePendingBottomSheetState
    extends ConsumerState<ViewLeavePendingBottomSheet> {
  int loginUserId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    if (mounted) {
      setState(() => loginUserId = userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'id': widget.id.toString(),
      'userId': loginUserId,
      'startDate': widget.startDate,
      'endDate': widget.endDate,
      'status': widget.status,
    });

    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewLeaveAndPendingListProvider(params));

    return Stack(
      children: [
        shiftListAsync.when(
          data: (shiftList) => _buildContent(context, shiftList),
          loading: () =>
              SizedBox(height: 350, child: Center(child: ColorLoader3())),
          error: (error, _) => SizedBox(
            height: 350,
            child: Center(child: Text("Error: $error")),
          ),
        ),
        if (_isLoading) Positioned.fill(child: Center(child: ColorLoader3())),
      ],
    );
  }

  Widget _buildContent(
      BuildContext context, List<ViewLeaveAndPendingModel> shiftList) {
    if (shiftList.isEmpty) {
      return const SizedBox(
        height: 350,
        child: Center(child: Text("No shift data available")),
      );
    }

    final shift = shiftList.first;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                const SizedBox(height: 20),
                _buildHeaderRow(context, shift),
                const SizedBox(height: 20),
                _buildInfoRow(
                    context, "Leave Type", _parseLeaveType(shift.type)),
                const DividerWidget(),
                _buildInfoRow(context, "From", shift.startTime ?? "-"),
                const DividerWidget(),
                _buildInfoRow(context, "To", shift.endTime ?? "-"),
                const DividerWidget(),
                const SizedBox(height: 8),
                Text("Purpose of Leave",
                    style: AppStyles.customTextStyle(
                        context, const Color(0xFF666666), FontWeight.w400, 14)),
                const SizedBox(height: 10),
                Text(shift.purpose ?? "-",
                    style: AppStyles.customTextStyle(
                        context, Colors.black, FontWeight.w500, 16)),
                const SizedBox(height: 20),
                if (widget.status == "Pending")
                  _buildEditButton(context, shift),
              ],
            ),
          ),
          _buildCloseButton(context),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(BuildContext context, ViewLeaveAndPendingModel shift) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text("${shift.status}",
              style: AppStyles.customTextStyle(
                  context, Colors.black, FontWeight.w600, 20)),
        ),
        if (widget.status == "Pending")
          GestureDetector(
            onTap: () => _confirmDelete(context, shift),
            child: SvgPicture.asset(
              ImageAndSvgUtils.TRASH_BIN_SVG,
              color: Constant.RED_PRIMARY,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(
                context, const Color(0xFF666666), FontWeight.w400, 14)),
        Text(value,
            style: AppStyles.customTextStyle(
                context, Colors.black, FontWeight.w500, 16)),
      ],
    );
  }

  Widget _buildEditButton(
      BuildContext context, ViewLeaveAndPendingModel shift) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          NavUtil.onBackPressed(context);
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => UpdateLeaveRequestBottomSheet(
              selectedLeaveType: _parseLeaveType(shift.type),
              shiftList: shift,
            ),
          );
        },
        style: AppStyles.outlineButtonStyle(),
        icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
        label: Text(
          'Edit',
          style: AppStyles.customTextStyle(
              context, const Color(0xFF268F5D), FontWeight.w500, 16),
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Positioned(
      top: -50,
      right: 12,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 5),
            ],
          ),
          child: const Icon(Icons.close, size: 24, color: Colors.black),
        ),
      ),
    );
  }

  String _parseLeaveType(String? value) {
    return value == 'HALF_DAY' ? 'Half a Day' : 'Full day';
  }

  Future<void> _confirmDelete(
      BuildContext context, ViewLeaveAndPendingModel shift) async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion",
      message:
          "Are you sure you want to delete this leave request? This action cannot be undone.",
      onConfirm: () async {
        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {
          setState(() => _isLoading = true);

          final params = {
            'selectedId': shift.leaveId.toString(),
            'userId': loginUserId,
          };

          final response = await ref.read(deleteShiftProvider(params).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error ?? "Something went wrong";

          Utils.printLog("Final Message: $message");

          if (message!.isNotEmpty) {
            Utils.showToasts(message, context, ToastGravity.CENTER);
          }

          ref.invalidate(getShiftLitProvider);
          if (mounted) {
            setState(() => _isLoading = false);
            NavUtil.onBackPressed(context);
          }
        } catch (e) {
          setState(() => _isLoading = false);
          Utils.printLog('Error deleting shift: $e');
        }
      },
    );
  }
}
