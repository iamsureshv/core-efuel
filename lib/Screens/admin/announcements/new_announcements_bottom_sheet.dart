import 'package:efuelsoft/common/app_imports.dart';

class AnnounceMentBottomSheet extends ConsumerStatefulWidget {
  final String header;

  const AnnounceMentBottomSheet({
    super.key,
    required this.header,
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
              child: const Center(child: ColorLoader3()),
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
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildDescriptionField(
      BuildContext context, CommonFieldsValidationNotifier validationState) {
    return CommonTextFieldWidget(
      header: StringsUtil.DESCREPTION_LABEL,
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.firstFieldError,
      controller: descriptionController,
      onChanged: (value) => ref
          .read(commonFormFieldsValidationProvider.notifier)
          .setfirstField(value),
      isLastField: true,
      maxLines: Constant.MAX_LINE_5,
      maxLength: Constant.MAX_LENGTH_500,
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_48,
      width: double.infinity,
      child: ElevatedButton(
        style: AppStyles.alertBoxButtonStyle(),
        onPressed: () => _onSubmitPressed(),
        child: Text(
          StringsUtil.SUBMIT_TEXT,
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_500,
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
      Utils.showToasts(StringsUtil.DESCRIPTION_CANNOT_BE_EMPTY, context,
          ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_SUBMIT,
      message: StringsUtil.SUBMIT_ANNOUNCEMENT_TEXT,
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
        StringsUtil.DESCRIPTION_FAILED_WARNING,
        context,
        ToastGravity.CENTER,
      );
    }
  }

  Map<String, dynamic> _getAnnouncementJsonData() {
    return {
      "description": descriptionController.text.trim(),
      "petrolPumpId": petrolPumpId,
      "userId": loginUserId
    };
  }
}
