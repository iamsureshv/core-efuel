import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/common/app_imports.dart';

class RejectedApprovalBottomSheet extends ConsumerStatefulWidget {
  const RejectedApprovalBottomSheet({
    super.key,
    required this.id,
    required this.requestData,
    required this.remarks,
  });

  final int id;
  final List<Map<String, dynamic>> requestData;
  final String remarks;

  @override
  RejectedPendingApprovalBottomSheetState createState() =>
      RejectedPendingApprovalBottomSheetState();
}

class RejectedPendingApprovalBottomSheetState
    extends ConsumerState<RejectedApprovalBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  int loginUserId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    _remarksController.text = widget.remarks;
    if (mounted) setState(() {});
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
            Positioned.fill(
                child: Container(
              color: Constant.transparent,
              child: ColorLoader3(),
            )),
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
            _buildHeader(context),
            SizedBox(height: Constant.SIZE_08),
            _buildDescription(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildRemarksField(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildActionButtons(context),
          ],
        ),
      ),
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

  Widget _buildRemarksField(BuildContext context) {
    return CommonTextFieldWidget(
      header: StringsUtil.REMARKS_TEXT,
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: null,
      controller: _remarksController,
      maxLines: Constant.MAX_LINE_3,
      maxLength: 500,
      isTransparent: true,
    );
  }

  Widget _buildActionButtons(BuildContext context) {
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
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertDeleteBoxButtonStyle(),
            onPressed: _onRejectPressed,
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

  Future<void> _onRejectPressed() async {
    final remarks = _remarksController.text.trim();

    if (remarks.isEmpty) {
      Utils.showToasts("Please enter remarks", context, ToastGravity.CENTER);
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
        'selectedId': widget.id,
        'request': widget.requestData,
        'userId': loginUserId,
        'status': "false",
        'remarks': remarks,
      };

      final response = await ref.read(rejectApprovalProvider(params).future);

      setState(() => _isLoading = false);

      Utils.showToasts(
          response.message ?? "Rejected",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);

      // Invalidate relevant providers
      ref.invalidate(getApprovalListProvider);
      ref.invalidate(getCreditAndSalaryApprovalListProvider);

      // ignore: use_build_context_synchronously
      NavUtil.onBackPressed(context);
      // ignore: use_build_context_synchronously
      NavUtil.navigateToWithReplacement(context, const AdminApprovalScreen());
    } catch (e) {
      setState(() => _isLoading = false);
      Utils.printLog('Rejection Error: $e');
    }
  }
}
