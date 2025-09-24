import 'package:efuelsoft/common/app_imports.dart';

class AddDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ViewExpensesModel? data;

  const AddDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddDGFuellingBottomSheet> createState() =>
      _AddDGFuellingBottomSheetState();
}

class _AddDGFuellingBottomSheetState
    extends ConsumerState<AddDGFuellingBottomSheet> {
  final volumeController = TextEditingController();
  final amountController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  File? receiptImage;
  String? receiptImageFile;

  int loginUserId = 0;
  int petrolPumpId = 0;
  int expanceId = 0;

  bool isLoading = false;
  bool isModified = true;

  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    if (widget.isEdit && widget.data != null) _initializeEditData(widget.data!);
  }

  Future<void> _fetchUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {});
  }

  void _initializeEditData(ViewExpensesModel data) {
    volumeController.text = data.volume?.toString() ?? '';
    amountController.text = data.totalAmount?.toString() ?? '';
    expanceId = data.expenseId ?? 0;
    receiptImageFile = data.dgFuelReceiptFile ?? "";

    _initialValues = {
      "volume": volumeController.text,
      "receiptImage": receiptImageFile ?? "",
    };

    // if (receiptImageFile?.isNotEmpty ?? false) {
    //   _base64ToFile(receiptImageFile!, data.dgFuelReceiptFile ?? "Receipt.png")
    //       .then((file) {
    //     setState(() {
    //       receiptImage = file;
    //     });
    //     ref.read(selectedImageProvider.notifier).setImage(file);
    //   });
    // }
  }

  // Future<File> _base64ToFile(String base64Str, String fileName) async {
  //   final bytes = base64Decode(base64Str);
  //   final dir = await getTemporaryDirectory();
  //   final file = File('${dir.path}/$fileName');
  //   return await file.writeAsBytes(bytes);
  // }

  Future<void> _captureReceipt() async {
    final picker = ImagePicker();
    Utils.takePicture(
      context,
      picker,
      showDocument: true,
      (croppedImage) async {
        setState(() {
          isModified = true;
          receiptImage = File(croppedImage.path);
          ref.read(selectedImageProvider.notifier).setImage(receiptImage!);
        });
      },
      onDocumentPicked: (docFile) async {
        setState(() {
          isModified = true;
          receiptImage = File(docFile.path);
          ref.read(selectedImageProvider.notifier).setImage(receiptImage!);
        });
      },
    );
  }

  double _getFuelPrice(AsyncValue<List<PriceDetailsModel>> prices) {
    return prices.maybeWhen(
      data: (list) {
        return list.firstWhereOrNull((e) => e.fuelType == "HSD")?.price ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  Map<String, dynamic> _getJsonPayload() => {
        "userId": loginUserId,
        "petrolPumpId": petrolPumpId,
        "litre": double.tryParse(volumeController.text),
        "totalAmount": double.tryParse(amountController.text),
      };

  void _handleSubmit() async {
    FocusScope.of(context).requestFocus(FocusNode());

    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateTwoFiels(
            context, volumeController.text, amountController.text);

    final hasChanges = !const MapEquality().equals(_initialValues, {
      "volume": volumeController.text,
      "receiptImage": receiptImageFile ?? "",
    });

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    if (!isValid) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        if (mounted) setState(() => isLoading = true);

        final params = {
          'jsonKey1': "dgFuellingInput",
          'jsonData': _getJsonPayload(),
          'filekeyname1': "receiptImage",
          "image1": receiptImage,
          'url': widget.isEdit
              ? "${NetworkUrl.updateExpensesUrl}?expenseId=$expanceId"
              : NetworkUrl.addExpensesUrl,
        };

        try {
          final provider = widget.isEdit
              ? updateDgFuelProvider(params)
              : addExpensesToAPiProvider(params);

          final response = await ref.read(provider.future);

          if (response.message?.isNotEmpty == true ||
              response.error?.isNotEmpty == true) {
            final message = response.message ?? response.error ?? "Success";
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getExpansesListProvider);
            ref.invalidate(getExpansesApprovalListProvider);
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
          }
        } catch (_) {
          // ignore: use_build_context_synchronously
          Utils.showToasts("Submission failed", context, ToastGravity.CENTER);
        } finally {
          if (mounted) setState(() => isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);
    final productPrices = ref.watch(getProductPriceListProvider("Fuel"));
    final pricePerLitre = _getFuelPrice(productPrices);

    final volume = double.tryParse(volumeController.text) ?? 0.0;
    final totalAmount = (volume * pricePerLitre).toStringAsFixed(2);
    amountController.text = totalAmount;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                _buildHeader(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildFormFields(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildReceiptField(),
                SizedBox(height: Constant.CONTAINER_SIZE_30),
                _buildActionButtons(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Constant.transparent,
                child: Center(child: ColorLoader3()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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

  Widget _buildFormFields(CommonFieldsValidationNotifier validationState) {
    return Row(
      children: [
        Expanded(
          child: CommonTextFieldWidget(
            header: "Volume*",
            placeholder: "Enter Number",
            errorText: validationState.firstFieldError,
            controller: volumeController,
            onChanged: (value) {
              final volume = double.tryParse(value) ?? 0.0;
              if (volume > 500) {
                volumeController.clear();
                ref
                    .read(commonFormFieldsValidationProvider.notifier)
                    .setfirstField(value);
                Utils.showToasts("Volume must be ≤ 500 litres", context,
                    ToastGravity.CENTER);
              } else {
                ref
                    .read(commonFormFieldsValidationProvider.notifier)
                    .setfirstField(value);
              }
            },
            isNumberEnable: true,
            isLastField: true,
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: CommonTextFieldWidget(
            header: "Total Amount*",
            placeholder: "Auto Calculated",
            errorText: validationState.secondFieldError,
            controller: amountController,
            onChanged: (value) {
              ref
                  .read(commonFormFieldsValidationProvider.notifier)
                  .setsecondField(value);
            },
            isReadOnly: true,
            isLastField: true,
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptField() {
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
                title: 'Please capture and upload the DG fuel receipt',
                buttonText: 'Capture Receipt',
              );
  }

  // Widget _buildReceiptField() {
  //   return receiptImage != null
  //       ? GestureDetector(
  //           onTap: () {
  //             NavUtil.navigateToPushScreen(
  //               context,
  //               ImagePreviewPage(imageUrls: [receiptImage]),
  //             );
  //           },
  //           child: Container(
  //             padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
  //             decoration: BoxDecoration(
  //               color: Constant.WHITE_SECONDARY,
  //               borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
  //             ),
  //             child: Row(
  //               children: [
  //                 SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
  //                 SizedBox(width: Constant.SIZE_10),
  //                 Expanded(
  //                   child: Text(
  //                     receiptImage!.path.split('/').last,
  //                     style: AppStyles.customTextStyle(
  //                       context,
  //                       Constant.BLACK_PRIMARY,
  //                       Constant.FONT_WEIGHT_400,
  //                       Constant.CONTAINER_SIZE_14,
  //                     ),
  //                   ),
  //                 ),
  //                 Utils.buildPopupMenu(
  //                   context: context,
  //                   onRemove: () {
  //                     setState(() => receiptImage = null);
  //                     ref.invalidate(selectedImageProvider);
  //                   },
  //                 ),
  //               ],
  //             ),
  //           ),
  //         )
  //       : DottedBoxCaptureButton(

  //         );
  // }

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
