import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:path/path.dart' as p;

class AddCertificateBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const AddCertificateBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddCertificateBottomSheet> createState() =>
      _AddCertificateBottomSheetState();
}

class _AddCertificateBottomSheetState
    extends ConsumerState<AddCertificateBottomSheet> {
  final TextEditingController _certificateController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final List<File> _receiptImages = [];
  final Map<String, dynamic> _initialValues = {};

  int _certificateId = 0;
  int _petrolPumpId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    if (widget.isEdit && widget.data != null) {
      _populateEditData(widget.data!);
    }
  }

  Future<void> _loadUserData() async {
    _petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  void _populateEditData(CertificateData data) {
    _certificateId = data.id ?? 0;
    _certificateController.text = data.certificateName ?? '';
    _dateController.text = data.expireDate ?? '';

    _initialValues["certificateName"] = _certificateController.text;
    _initialValues["date"] = _dateController.text;
    _initialValues["image"] = [];

    if (data.imageDetails != null && data.imageDetails!.isNotEmpty) {
      _decodeBase64Images(data.imageDetails!);
    }
  }

  Future<void> _decodeBase64Images(List<ImageDetails> details) async {
    List<File> images = [];
    for (var detail in details) {
      if (detail.certificateImages != null &&
          detail.certificateImages!.isNotEmpty) {
        final file = await _base64ToFile(
          detail.certificateImages!,
          detail.imageName ?? 'file.png',
        );
        images.add(file);
      }
    }

    if (mounted) {
      setState(() {
        _receiptImages.addAll(images);
        _initialValues["image"] = images.map((f) => f.path).toList();
      });
    }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  // Future<void> _captureReceipt() async {
  //   final picker = ImagePicker();
  //   Utils.takePicture(
  //     context,
  //     picker,
  //     showDocument: true,
      
  //     (cropped) {
  //       setState(() {
  //         _receiptImages.add(File(cropped.path));
  //       });
  //     },
  //     onDocumentPicked: (docFile) async {
  //       setState(() {
  //         _receiptImages.add(File(docFile.path));
  //       });
  //     },
  //   );
  // }


  Future<void> _captureReceipt(String certificate) async {
  final picker = ImagePicker();

  Utils.takePicture(
    context,
    picker,
    showDocument: true,

    (cropped) async {
      if (cropped == null) return;

      // Format date
      String date = DateTime.now().toIso8601String().split('T').first; 

    Utils.printLog("certificate ::: $certificate");
      String customName = "${certificate}_$date.jpg";

      // Get app directory
      final appDir = await getApplicationDocumentsDirectory();
      final savedImage = await File(cropped.path).copy('${appDir.path}/$customName');

      setState(() {
        _receiptImages.add(savedImage);
      });
    },

    onDocumentPicked: (docFile) async {
      if (docFile == null) return;

      String date = DateTime.now().toIso8601String().split('T').first;
      String extension = p.extension(docFile.path);
      String customName = "${certificate}_$date$extension";

      final appDir = await getApplicationDocumentsDirectory();
      final savedDoc = await File(docFile.path).copy('${appDir.path}/$customName');

      setState(() {
        _receiptImages.add(savedDoc);
      });
    },
  );
}


  void _selectDate() {
    final now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      currentTime: now,
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210),
      onConfirm: (date) {
        _dateController.text = DateFormat('dd-MM-yyyy').format(date);
      },
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> _buildCertificateJson() {
    return {
      "id": widget.isEdit ? _certificateId : null,
      "petrolPumpId": _petrolPumpId,
      "certificateName": _certificateController.text,
      "expireDate": _dateController.text,
    }..removeWhere((_, value) => value == null);
  }

  Future<void> _submitForm() async {
    final provider = ref.read(addExpensesProvider.notifier);
    final isValid =
        provider.validateCertificates(context, _certificateController.text);

    if (!isValid) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
      return;
    }

    final newValues = {
      "certificateName": _certificateController.text,
      "date": _dateController.text,
      "image": _receiptImages.map((f) => f.path).toList(),
    };

    final hasChanges = !const DeepCollectionEquality.unordered()
        .equals(_initialValues, newValues);

    // debugPrint("---- Change Detection ----");
    // debugPrint("Initial values: $_initialValues");
    // debugPrint("Current values: $newValues");
    // debugPrint("Has Changes? $hasChanges");

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    if (_receiptImages.isEmpty) {
      Utils.showToasts(
          "Please upload certificate", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Submission?",
      message: "You have uploaded the image. Do you want to submit it now?",
      onConfirm: () async {
        setState(() => _isLoading = true);
        try {
          final payload = {
            'jsonKey1': "certificateData",
            'jsonData': _buildCertificateJson(),
            'filekeyname3': "files",
            'image3': _receiptImages,
            'url': widget.isEdit
                ? NetworkUrl.updateCertificateUrl
                : NetworkUrl.addCertificateUrl,
          };

          final response = widget.isEdit
              ? await ref.read(updateCertificateProvider(payload).future)
              : await ref.read(addCertificateAPiProvider(payload).future);

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          Utils.showToasts(
              message ?? "Something went wrong", context, ToastGravity.CENTER);

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getAllCertificateProvider);
            NavUtil.navigateToPushScreen(context, const CertificateList());
          }
        } catch (e, st) {
          debugPrint("Error in submitForm: $e\n$st");
          setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final validation = ref.watch(addExpensesProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                _buildHeader(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                CommonTextFieldWidget(
                  header: "Certificate Name*",
                  placeholder: StringsUtil.ENTER_TEXT,
                  errorText: validation.totalAmountError,
                  controller: _certificateController,
                  onChanged: (val) => ref
                      .read(addExpensesProvider.notifier)
                      .setTotalAmount(val),
                  isLastField: true,
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                CommonDateFieldWidget(
                  header: "Expiry Date*",
                  controller: _dateController,
                  onTaped: (_) => _selectDate(),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                if (_receiptImages.length < 2)
                  DottedBoxCaptureButton(
                    onPressed: ()async{
                      Utils.printLog(" _certificateController.text  :::${_certificateController.text}");
                      if(_certificateController.text.isEmpty){
                        Utils.showToasts("Please enter certificate name", context, ToastGravity.CENTER);
                        return;
                      }else{
await _captureReceipt(_certificateController.text);
                      }

                    },
                    title:
                        'Upload all required certificates in PDF format. Multiple files are allowed. Max file size: 5 MB.',
                    buttonText: 'Upload Certificate',
                  ),
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                if (_receiptImages.isNotEmpty) _buildImageList(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildActions(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
            if (_isLoading)
              Center(
                child: SizedBox(
                    height: Constant.CONTAINER_SIZE_320, child: ColorLoader3()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragIndicatorWidget(),
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          Text(
            widget.header,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          if (!widget.isEdit) ...[
            SizedBox(
              height: Constant.CONTAINER_SIZE_15,
            ),
            Text(
              "Upload Certificates of Petrol Pump and Tank Truck",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_18,
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildImageList() {
    return Column(
      children: _receiptImages.map((image) {
        final name = image.path.split('/').last;
        return GestureDetector(
          onTap: () => NavUtil.navigateToPushScreen(
            context,
            ImagePreviewPage(imageUrls: [image]),
          ),
          child: Container(
            padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
            margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
            decoration: BoxDecoration(
              color: Constant.WHITE_SECONDARY,
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  ImageAndSvgUtils.IMG_PLACEHOLDER,
                  color: Constant.BLACK_SECONDARY,
                ),
                SizedBox(width: Constant.SIZE_10),
                Expanded(
                  child: Text(
                    name,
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
                  onRemove: () => setState(() => _receiptImages.remove(image)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: AppStyles.outlineButtonStyle(),
            onPressed: () => NavUtil.onBackPressed(context),
            child: Text(
              'Cancel',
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
            onPressed: _submitForm,
            style: AppStyles.alertBoxButtonStyle(),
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
        ),
      ],
    );
  }
}
