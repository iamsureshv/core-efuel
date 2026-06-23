import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingAdvanceSalaryBottomSheet extends ConsumerStatefulWidget {
  final AdvanceSalaryList data;

  const ViewPendingAdvanceSalaryBottomSheet({super.key, required this.data});

  @override
  ConsumerState<ViewPendingAdvanceSalaryBottomSheet> createState() =>
      _ViewPendingAdvanceSalaryBottomSheetState();
}

class _ViewPendingAdvanceSalaryBottomSheetState
    extends ConsumerState<ViewPendingAdvanceSalaryBottomSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildBottomSheetContent(context),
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

  Widget _buildBottomSheetContent(BuildContext context) {
    final bool hasRemarks =
        widget.data.remarks != null && widget.data.remarks!.isNotEmpty;

    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
        decoration: BoxDecoration(
          color: Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        ),
        child: hasRemarks
            ? _buildRemarksView(context)
            : _buildDetailsView(context),
      ),
    );
  }

  Widget _buildRemarksView(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragIndicatorWidget(),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
          Text("Remarks",
              style: AppStyles.customTextStyle(context, Colors.grey,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
          SizedBox(height: Constant.SIZE_10),
          Text(widget.data.remarks ?? "",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        ],
      ),
    );
  }

  Widget _buildDetailsView(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragIndicatorWidget(),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
          _buildHeaderWithDelete(context),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
          _buildLabelValue("Date of Request",
              Utils.toSlashDateFormat(widget.data.requestedDate ?? "")),
          _buildDivider(),
          _buildLabelValue(
              "Requested Amount", widget.data.requestedAmount?.toString() ?? "",
              isIcon: true),
          _buildDivider(),
          if (widget.data.status != 'Pending') ...[
            _buildLabelValue(
                "Approved Amount", widget.data.approvedAmount?.toString() ?? "",
                isIcon: true),
            _buildDivider(),
          ],
          Text("Purpose",
              style: AppStyles.customTextStyle(context, Colors.grey,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
          SizedBox(height: Constant.SIZE_10),
          Text(widget.data.purpose ?? "",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
          if (widget.data.status == "Pending") _buildEditButton(context),
        ],
      ),
    );
  }

  Widget _buildHeaderWithDelete(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Advance Salary Details",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
        if (widget.data.status == "Pending")
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG,
                color: Constant.RED_PRIMARY),
          ),
      ],
    );
  }

  Widget _buildLabelValue(String label, String value, {bool isIcon = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(context, Colors.grey,
                    Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  (isIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (isIcon) ? SizedBox(width: Constant.SIZE_04) : Container(),
                  Text(value,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => const DividerWidget();

  Widget _buildEditButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          ref.invalidate(commonFormFieldsValidationProvider);
          NavUtil.onBackPressed(context);
          Utils.showAnimatedBottomDialog(
            context: context,
            header: "",
            child: CreateAdvanceSalaryBottomSheet(
              isEdit: true,
              selectedAdvanceSalaryData: widget.data,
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

  Future<void> _confirmDelete(BuildContext context) {
    return Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: _deleteAdvanceSalary,
    );
  }

  Future<void> _deleteAdvanceSalary() async {
    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.showToasts(
          StringsUtil.NO_CONNECTION_TEXT,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.BOTTOM);
      return;
    }

    try {
      setState(() => _isLoading = true);

      final params = {'userId': widget.data.id};
      final response =
          await ref.read(deleteAdvanceSalaryProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;
      if (message?.isNotEmpty == true) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message!, context, ToastGravity.CENTER);
      }

      final advanceSalaryListKey =
          jsonEncode({"userId": widget.data.userId.toString()});
      ref.invalidate(getAdvanceSalaryListProvider(advanceSalaryListKey));

      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog("Deletion error: $e");
    }
  }
}
