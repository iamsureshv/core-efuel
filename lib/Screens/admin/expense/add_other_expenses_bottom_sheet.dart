import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class AddOtherDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ViewOtherExpanseModel? data;

  const AddOtherDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddOtherDGFuellingBottomSheet> createState() =>
      _AddOtherDGFuellingBottomSheetState();
}

class _AddOtherDGFuellingBottomSheetState
    extends ConsumerState<AddOtherDGFuellingBottomSheet> {
  final titleController = TextEditingController();
  final dateController = TextEditingController();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();

  File? receiptImage;
  String? receiptImageFile;
  int roleId = 0;

  int loginUserId = 0;
  int petrolPumpId = 0;
  int expanceId = 0;
  bool isLoading = false;

  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    if (widget.isEdit && widget.data != null) _populateEditData(widget.data!);
  }

  Future<void> _fetchUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    roleId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERROLEID);
    setState(() {});
  }

  void _populateEditData(ViewOtherExpanseModel data) {
    titleController.text = data.title ?? '';
    amountController.text = data.amount?.toString() ?? '';
    descriptionController.text = data.description ?? '';
    dateController.text = data.expenseDate ?? '';
    expanceId = data.id ?? 0;
    receiptImageFile = data.billImage;

    _initialValues = {
      "title": titleController.text,
      "date": dateController.text,
      "description": descriptionController.text,
      "amount": amountController.text,
    };
  }

  Future<void> _captureReceipt() async {
    final picker = ImagePicker();
    Utils.takePicture(
      context,
      picker,
      showDocument: true,
      (croppedImage) async {
        setState(() {
          receiptImage = File(croppedImage.path);
        });
      },
      onDocumentPicked: (docFile) async {
        setState(() {
          receiptImage = File(docFile.path);
        });
      },
    );
  }

  Future<void> _selectDate() async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      minTime: DateTime(now.year, now.month, now.day),
      maxTime: now.add(const Duration(days: 365)),
      currentTime: now,
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      onConfirm: (date) {
        setState(() {
          dateController.text = DateFormat('dd-MM-yyyy').format(date);
        });
      },
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> _buildJsonPayload() => {
        "title": titleController.text,
        "amount": double.tryParse(amountController.text),
        "description": descriptionController.text,
        "expenseDate": dateController.text,
        "petrolPumpId": petrolPumpId,
        "userId": loginUserId,
        "roleId": roleId,
      };

  void _handleSubmit() async {
    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateThreeFields(context, titleController.text,
            amountController.text, descriptionController.text);

    if (!isValid) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
      return;
    }

    final hasChanges = !const MapEquality().equals(_initialValues, {
      "title": titleController.text,
      "date": dateController.text,
      "description": descriptionController.text,
      "amount": amountController.text,
    });

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATE_HEADER
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        setState(() => isLoading = true);

        final params = {
          'jsonKey1': "otherExpensesInput",
          'jsonData': _buildJsonPayload(),
          'filekeyname1': "billImage",
          'image1': receiptImage,
          'url': widget.isEdit
              ? "${NetworkUrl.updateOtherExpensesUrl}?expenseId=$expanceId"
              : NetworkUrl.addOtherExpensesUrl,
        };

        try {
          final provider = widget.isEdit
              ? updateOtherExpensesProvider(params)
              : addOtherExpensesToAPiProvider(params);

          final response = await ref.read(provider.future);
          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (message != null && message.isNotEmpty) {
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getExpansesListProvider);
            ref.invalidate(getExpansesApprovalListProvider);
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
          }
        } catch (_) {
          Utils.showToasts(
              StringsUtil.SOMETHING_WENT_WRONG,
              // ignore: use_build_context_synchronously
              context,
              ToastGravity.CENTER);
        } finally {
          setState(() => isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(context),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildFormFields(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildImageSection(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildActionButtons(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
            if (isLoading)
              SizedBox(
                  height: Constant.CONTAINER_SIZE_320,
                  child: Center(child: ColorLoader3())),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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

  Widget _buildFormFields(CommonFieldsValidationNotifier validationState) {
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Title*",
          placeholder: StringsUtil.ENTER_TEXT,
          errorText: validationState.firstFieldError,
          controller: titleController,
          onChanged: (val) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setfirstField(val),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                isDecimal: true,
                header: "Amount*",
                placeholder: "Enter Number",
                errorText: validationState.secondFieldError,
                controller: amountController,
                // isNumberEnable: true,
                onChanged: (val) => ref
                    .read(commonFormFieldsValidationProvider.notifier)
                    .setsecondField(val),
              ),
            ),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
              child: CommonDateFieldWidget(
                header: "Date*",
                controller: dateController,
                onTaped: (_) => _selectDate(),
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        CommonTextFieldWidget(
          header: "Description*",
          placeholder: StringsUtil.ENTER_TEXT,
          errorText: validationState.thirdFieldError,
          controller: descriptionController,
          onChanged: (val) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setThirdField(val),
          isLastField: true,
          maxLines: 7,
          maxLength: 500,
        ),
      ],
    );
  }

  Widget _buildImageSection() {
    return receiptImage != null
        ? GestureDetector(
            onTap: () => NavUtil.navigateToPushScreen(
              context,
              ImagePreviewPage(imageUrls: [receiptImage!.path]),
            ),
            child: Container(
              padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
              decoration: BoxDecoration(
                color: Constant.WHITE_SECONDARY,
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                  SizedBox(width: Constant.SIZE_10),
                  Expanded(
                    child: Text(
                      receiptImage!.path.split('/').last,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ),
                  Utils.buildPopupMenu(
                    context: context,
                    onRemove: () {
                      setState(() => receiptImage = null);
                    },
                  ),
                ],
              ),
            ),
          )
        : receiptImageFile != null
            ? GestureDetector(
                onTap: () => NavUtil.navigateToPushScreen(
                  context,
                  ImagePreviewPage(imageUrls: [receiptImageFile]),
                ),
                child: Container(
                  padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                      SizedBox(width: Constant.SIZE_10),
                      Expanded(
                        child: Text(
                          receiptImageFile ?? "",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                      ),
                      Utils.buildPopupMenu(
                        context: context,
                        onRemove: () {
                          setState(() => receiptImageFile = null);
                        },
                      ),
                    ],
                  ),
                ),
              )
            : DottedBoxCaptureButton(
                onPressed: _captureReceipt,
                title: 'Capture and upload physical Bill',
                buttonText: 'Capture Receipt',
              );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: OutlinedButton(
              onPressed: () => NavUtil.onBackPressed(context),
              style: AppStyles.outlineButtonStyle(),
              child: Text(
                'Cancel',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
              ),
              child: Text(
                widget.isEdit ? 'Update' : 'Submit',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
