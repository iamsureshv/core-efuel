import 'package:efuelsoft/Screens/admin/approval_screens/advances_salary_rejection_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewAdvanceSalaryApprovalBottomSheet extends ConsumerStatefulWidget {
  const ViewAdvanceSalaryApprovalBottomSheet(
      {super.key, required this.requestData});
  final AdvanceAndCreditListModel requestData;

  @override
  ViewAdvanceSalaryApprovalBottomSheetState createState() =>
      ViewAdvanceSalaryApprovalBottomSheetState();
}

class ViewAdvanceSalaryApprovalBottomSheetState
    extends ConsumerState<ViewAdvanceSalaryApprovalBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;

  int loginUserId = 0;
  bool isLoading = false;
  bool isModified = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildBottomSheetContent(context),
          if (_isLoading)
            SizedBox(
                height: Constant.CONTAINER_SIZE_350,
                child: Center(child: ColorLoader3())),
          _buildCloseButton(context),
        ],
      ),
    );
  }

  Widget _buildBottomSheetContent(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        color: Constant.WHITE_PRIMARY,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle("Advance Salary"),
            SizedBox(height: Constant.SIZE_10),
            _buildLabelAndValue("Advance Amount",
                widget.requestData.requestedAmount.toString()),
            const DividerWidget(),
            _buildLabelAndValue(
                "Employee Name", widget.requestData.requestedByUser ?? ""),
            const DividerWidget(),
            _buildLabelAndValue("Purpose of Advance",
                widget.requestData.requestedPurpose ?? ""),
            const DividerWidget(),
            _buildApprovalAmountField(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildActionButtons(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ],
    );
  }

  Widget _buildLabelAndValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w400, Constant.CONTAINER_SIZE_14),
        ),
        SizedBox(height: Constant.SIZE_02),
        Text(
          value,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20),
        ),
      ],
    );
  }

  Widget _buildApprovalAmountField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Approve Amount",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w400, Constant.CONTAINER_SIZE_14),
        ),
        SizedBox(height: Constant.SIZE_08),
        TextField(
          controller: _remarksController,
          maxLines: Constant.MAX_LINE_1,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
          ],
          keyboardType: TextInputType.number,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w400, Constant.CONTAINER_SIZE_14),
          decoration: InputDecoration(
            hintText: StringsUtil.ENTER_TEXT,
            hintStyle: AppStyles.customTextStyle(context, Constant.GREYISH_BLUE,
                Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
            labelStyle: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              NavUtil.onBackPressed(context);
              _showRejectionBottomSheet(context);
            },
            style: AppStyles.errorOutlineButtonStyle(),
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(context, Constant.RED_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_10),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              minimumSize: Size(double.infinity, Constant.CONTAINER_SIZE_50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
            ),
            onPressed: _handleApproval,
            child: Text(
              StringsUtil.APPROVED_TEXT,
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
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
                  color: Constant.BLACK_PRIMARY, blurRadius: Constant.SIZE_05),
            ],
          ),
          child: Icon(Icons.close,
              size: Constant.CONTAINER_SIZE_24, color: Constant.BLACK_PRIMARY),
        ),
      ),
    );
  }

  void _showRejectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_16)),
      ),
      builder: (context) {
        return AdvanceSalaryRejectionBottomSheet(
            requestData: widget.requestData);
      },
    );
  }

  Future<void> _handleApproval() async {
    final remarks = _remarksController.text.trim();

    if (remarks.isEmpty) {
      Utils.showToasts(
          "Please fill approve amount", context, ToastGravity.CENTER);
      return;
    }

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
        'selectedId': widget.requestData.requestedId,
        'userId': loginUserId,
        'status': "true",
        'remarks': remarks,
        'approvedAmount': remarks,
      };

      Utils.printLog("Json Params $params");

      final response =
          await ref.read(approveAdvanceSalaryProvider(params).future);

      setState(() => _isLoading = false);

      if (response != null) {
        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error;
        // ignore: use_build_context_synchronously
        Utils.showToasts(message ?? "Success", context, ToastGravity.CENTER);
        ref.invalidate(getCreditAndSalaryApprovalListProvider);
        ref.invalidate(getAdvanceSalaryListProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog('Approval Error: $e');
    }
  }
}
//350