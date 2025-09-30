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
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    _isInitialized = true;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'id': loginUserId,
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
          loading: () => SizedBox(
              height: Constant.CONTAINER_SIZE_350,
              child: Center(child: ColorLoader3())),
          error: (error, _) => SizedBox(
            height: Constant.CONTAINER_SIZE_350,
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
      return SizedBox(
        height: Constant.CONTAINER_SIZE_350,
        child: Center(
            child: Text(
          "No data available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_20,
          ),
        )),
      );
    }

    final shift = shiftList.first;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildHeaderRow(context, shift),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildInfoRow(
                    context, "Leave Type", _parseLeaveType(shift.type)),
                const DividerWidget(),
                _buildInfoRow(context, "From",
                    Utils.toSlashDateFormat(shift.startTime ?? "-")),
                const DividerWidget(),
                _buildInfoRow(context, "To",
                    Utils.toSlashDateFormat(shift.endTime ?? "-")),
                const DividerWidget(),
                SizedBox(height: Constant.SIZE_08),
                Text("Purpose of Leave",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14)),
                SizedBox(height: Constant.SIZE_10),
                Text(shift.purpose ?? "-",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16)),
                if (widget.status == StringsUtil.REJECTED_LABEL) ...[
                  const DividerWidget(),
                  SizedBox(height: Constant.SIZE_08),
                  Text("Rejected Remarks",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14)),
                  SizedBox(height: Constant.SIZE_10),
                  Text(shift.remarks ?? "-",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)),
                ],
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                if (widget.status == StringsUtil.PENDING_LABEL)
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
          child: Text(
              widget.status == StringsUtil.PENDING_LABEL
                  ? "Requested for leave"
                  : widget.status == "Leave"
                      ? "Approved Leave"
                      : "Rejected leave Request",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
        ),
        if (widget.status == StringsUtil.PENDING_LABEL)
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
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          const Text(":"),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16)),
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton(
      BuildContext context, ViewLeaveAndPendingModel shift) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          NavUtil.onBackPressed(context);
          Utils.showAnimatedBottomDialog(
            context: context,
            header: "Leave Request",
            child: LeaveRequestBottomSheet(
              selectedLeaveType: _parseLeaveType(shift.type),
              isEdit: true,
              leaveData: shift,
            ),
          );
        },
        style: AppStyles.outlineButtonStyle(),
        icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
        label: Text(
          'Edit',
          style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
        ),
      ),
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
              BoxShadow(color: Colors.black26, blurRadius: Constant.SIZE_05),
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

  String _parseLeaveType(String? value) {
    return value == 'HALF_DAY' ? 'Half a Day' : 'Full day';
  }

  Future<void> _confirmDelete(
      BuildContext context, ViewLeaveAndPendingModel shift) async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_DELETION_HEADER,
      message: StringsUtil.CONFIRM_DELETE_LEAVE_MSG,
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
              : response.error ?? StringsUtil.SOMETHING_WENT_WRONG;

          Utils.printLog("Final Message: $message");

          if (message!.isNotEmpty) {
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
          }

          ref.invalidate(getShiftLitProvider);
          if (mounted) {
            setState(() => _isLoading = false);
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
          }
        } catch (e) {
          setState(() => _isLoading = false);
        }
      },
    );
  }
}
