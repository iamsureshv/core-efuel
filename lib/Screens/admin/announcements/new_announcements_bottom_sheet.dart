import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_notifier.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';

class AnnounceMentBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const AnnounceMentBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<AnnounceMentBottomSheet> createState() =>
      _AnnounceMentBottomSheetState();
}

class _AnnounceMentBottomSheetState
    extends ConsumerState<AnnounceMentBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        _buildBottomSheetContent(context, validationState),
        if (_isLoading)
          SizedBox(
            height:  Constant.CONTAINER_SIZE_320,
            child: Center(
              child: ColorLoader3()
            ),
          ),
      ],
    );
  }

  Widget _buildBottomSheetContent(
      BuildContext context, AddExpensesState validationState) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Constant.CONTAINER_SIZE_16,
        Constant.CONTAINER_SIZE_10,
        Constant.CONTAINER_SIZE_16,
        Constant.SIZE_00,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDragIndicator(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildHeaderText(context),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildDescriptionField(context, validationState),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            _buildSubmitButton(context),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
          ],
        ),
      ),
    );
  }

  Widget _buildDragIndicator() {
    return Center(
      child: Container(
        width: Constant.CONTAINER_SIZE_40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeaderText(BuildContext context) {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildDescriptionField(
      BuildContext context, AddExpensesState validationState) {
    return CommonTextFieldWidget(
      header: "Description",
      placeholder: "Enter Text",
      errorText: validationState.totalAmountError,
      controller: descriptionController,
      onChanged: (value) =>
          ref.read(addExpensesProvider.notifier).setTotalAmount(value),
      isLastField: true,
      maxLines: 5,
      maxLength: 500,
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_48,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
          padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_12),
        ),
        onPressed: () => _onSubmitPressed(),
        child: Text(
          'Submit',
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  void _onSubmitPressed() {
    if (!mounted) return;

    FocusScope.of(context).unfocus();

    final isValid = ref
        .read(addExpensesProvider.notifier)
        .validateCertificates(context, descriptionController.text);

    if (!isValid) {
      Utils.showToasts(
          "Description cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Approval?",
      message:
          "Are you sure you want to submit the announcement? This action cannot be undone?",
      onConfirm: _submitAnnouncementSafely,
    );
  }

  Future<void> _submitAnnouncementSafely() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final response = await ref.read(
        createPostApiProvider({
          'jsonData': _getAnnouncementJsonData(),
          'url': NetworkUrl.createAnnounceMentUrl,
        }).future,
      );

      if (!mounted) return;

      final isSuccess = response.message?.isNotEmpty == true;
      final message = isSuccess ? response.message : response.error;

      Utils.showToasts(
        message ?? 'Something went wrong',
        context,
        ToastGravity.CENTER,
      );

      setState(() => _isLoading = false);

      if (isSuccess) {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      Utils.showToasts(
        "Failed to submit announcement. Please try again.",
        context,
        ToastGravity.CENTER,
      );
    }
  }

  Map<String, dynamic> _getAnnouncementJsonData() {
    return {
      "description": descriptionController.text,
      "petrolPumpId": petrolPumpId,
    };
  }
} 