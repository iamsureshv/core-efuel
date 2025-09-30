import 'package:efuelsoft/common/app_imports.dart';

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
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      children: [
        _buildBottomSheetContent(context, validationState),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: Center(child: ColorLoader3()),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomSheetContent(
      BuildContext context, CommonFieldsValidationNotifier validationState) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Constant.CONTAINER_SIZE_16,
        Constant.SIZE_10,
        Constant.CONTAINER_SIZE_16,
        Constant.SIZE_00,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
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
      BuildContext context, CommonFieldsValidationNotifier validationState) {
    return CommonTextFieldWidget(
      header: "Description",
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.firstFieldError,
      controller: descriptionController,
      onChanged: (value) => ref
          .read(commonFormFieldsValidationProvider.notifier)
          .setfirstField(value),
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
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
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

    FocusScope.of(context).requestFocus(FocusNode());

    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateSingleFiels(context, descriptionController.text);

    if (!isValid) {
      Utils.showToasts(
          "Description cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Submit?",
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
        message ?? StringsUtil.SOMETHING_WENT_WRONG,
        context,
        ToastGravity.CENTER,
      );

      setState(() => _isLoading = false);

      if (isSuccess) {
        NavUtil.onBackPressed(context);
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
      "userId": loginUserId
    };
  }
}
