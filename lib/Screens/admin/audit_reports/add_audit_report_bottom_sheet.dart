import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';

class AddAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final AuditData? data;

  const AddAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddAuditReportBottomSheet> createState() =>
      _AddAuditReportBottomSheetState();
}

class _AddAuditReportBottomSheetState
    extends ConsumerState<AddAuditReportBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  Map<String, String> _initialValues = {};

  File? receiptImage;
  String? receiptImageFile;
  bool _isLoading = false;
  int auditId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit && widget.data != null) _populateInitialData();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  void _populateInitialData() {
    final data = widget.data!;
    auditId = data.id ?? 0;
    descriptionController.text = data.auditRemark ?? "";
    receiptImageFile = data.auditDocName;

    _initialValues = {
      "description": descriptionController.text,
      "receiptImage": receiptImageFile ?? "",
    };
  }

  Future<void> _captureReceipt() async {
    final picker = ImagePicker();
    Utils.takePicture(
      context,
      picker,
      showDocument: true,
      (croppedImage) async {
        final file = File(croppedImage.path);

        setState(() {
          receiptImage = file;
        });
      },
      onDocumentPicked: (docFile) async {
        final file = File(docFile.path);

        setState(() {
          receiptImage = file;
        });
      },
    );
  }

  void _handleSubmit() {
    final hasChanges = !const MapEquality().equals(_initialValues, {
      "description": descriptionController.text,
      "receiptImage": receiptImageFile ?? "",
    });

    if (receiptImage == null && receiptImageFile == null) {
      Utils.showToasts("Please upload report", context, ToastGravity.CENTER);
      return;
    }

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts(
          StringsUtil.NO_CHANGES_DETECTED, context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit ? "Confirm Update" : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: _submitAuditData,
    );
  }

  Future<void> _submitAuditData() async {
    setState(() => _isLoading = true);

    final params = {
      'jsonKey1': "auditDetails",
      'jsonData': widget.isEdit ? _getUpdateJson() : _getCreateJson(),
      'filekeyname1': "file",
      "image1": receiptImage,
      'url': widget.isEdit
          ? NetworkUrl.updateAuditReportUrl
          : NetworkUrl.addAuditReportUrl,
    };

    try {
      final provider = widget.isEdit
          ? updateOtherExpensesProvider
          : addAuditReportAPiProvider;
      final SuccessErrorMessageModel response =
          await ref.read(provider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Utils.showToasts(message, context, ToastGravity.CENTER);
          ref.invalidate(getAuditByDateReportProvider);
          NavUtil.onBackPressed(context);
        });
      }
    } catch (_) {
      Utils.showToasts(
        StringsUtil.SOMETHING_WENT_WRONG,
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _getCreateJson() => {
        "auditRemark": descriptionController.text,
        "petrolPumpId": petrolPumpId,
        "auditReportType": widget.header,
      };

  Map<String, dynamic> _getUpdateJson() => {
        "id": auditId,
        "auditRemark": descriptionController.text,
      };

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_16,
            vertical: Constant.CONTAINER_SIZE_16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DragIndicatorWidget(),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              Text(
                widget.isEdit
                    ? "Update ${widget.header}"
                    : "Add ${widget.header}",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildImageSection(context),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              CommonTextFieldWidget(
                header: "Audit Remarks",
                placeholder: "Enter Name",
                errorText: validationState.descriptionError,
                controller: descriptionController,
                onChanged: (val) =>
                    ref.read(addExpensesProvider.notifier).setDescription(val),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_24),
              _buildButtons(),
              SizedBox(height: Constant.SIZE_10),
            ],
          ),
        ),
        if (_isLoading)
          SizedBox(
              height: Constant.CONTAINER_SIZE_320,
              child: Center(child: ColorLoader3())),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context) {
    if (receiptImage != null) {
      return GestureDetector(
        onTap: () => NavUtil.navigateToPushScreen(
          context,
          ImagePreviewPage(imageUrls: [receiptImage]),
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
              // const Icon(Icons.image, color: Constant.BLACK_PRIMARY),
              SizedBox(width: Constant.SIZE_10),
              Expanded(
                child: Text(
                  receiptImage!.path.split('/').last,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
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
      );
    } else if (receiptImageFile != null) {
      return GestureDetector(
        onTap: () => NavUtil.navigateToPushScreen(
          context,
          ImagePreviewPage(imageUrls: [receiptImageFile]),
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
                  receiptImageFile ?? "",
                  // receiptImage!.path.split('/').last,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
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
      );
    }
    return DottedBoxCaptureButton(
      onPressed: _captureReceipt,
      title: 'Please upload the report (PDF/JPG format, max 5 MB)',
      buttonText: 'Upload',
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () => NavUtil.onBackPressed(context),
              child: Text(
                'Cancel',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: ElevatedButton(
              style: AppStyles.alertBoxButtonStyle(),
              onPressed: _handleSubmit,
              child: Text(
                widget.isEdit ? 'Update' : 'Submit',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
