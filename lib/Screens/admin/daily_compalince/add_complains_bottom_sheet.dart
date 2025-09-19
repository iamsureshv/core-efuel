import 'package:efuelsoft/common/app_imports.dart';

class AddComplainsBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ComplianceList? data;

  const AddComplainsBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddComplainsBottomSheet> createState() =>
      _AddComplainsBottomSheetState();
}

class _AddComplainsBottomSheetState
    extends ConsumerState<AddComplainsBottomSheet> {
  File? receiptImage;
  File? editImage;
  String? originalImagePath;
  late final ImagePicker picker = ImagePicker();
  int petrolPumpId = 0;
  int complainesId = 0;
  String currentDateTime = "";

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initUserData();
    if (widget.isEdit) _initEditData();
  }

  Future<void> _initUserData() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    currentDateTime = Utils.getcurrentDateAndTime();

    setState(() {});
  }

  void _initEditData() async {
    final imagePath = widget.data?.toiletMaintannce?.fileName ?? '';
    final base64Image = widget.data?.toiletMaintannce?.image ?? '';
    complainesId = widget.data?.id ?? 0;
    originalImagePath = imagePath;

    // if (base64Image.isNotEmpty && imagePath.isNotEmpty) {
    //   final file = await _base64ToFile(base64Image, imagePath);
      setState(() {
        editImage = File(imagePath);
      });
      // ref.read(selectedImageProvider.notifier).setImage(file);
    // }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  Future<void> _captureReceipt() async {
    Utils.takePicture(
      context,
      picker,
      (croppedImage) {
        setState(() {
          receiptImage = File(croppedImage.path);
          Utils.printLog("File Name $receiptImage");

          ref.read(selectedImageProvider.notifier).setImage(receiptImage!);
        });
      },
      customFileName: "complaines_$currentDateTime.jpg",
    );
  }

  Map<String, dynamic> _buildJsonData() {
    return widget.isEdit
        ? {"id": complainesId}
        : {"petrolPumpId": petrolPumpId};
  }

  Future<void> _submitData() async {
    if (receiptImage == null) {
      Utils.showToasts("Please select image", context, ToastGravity.CENTER);
      return;
    }

    if (widget.isEdit &&
        receiptImage!.path.split('/').last == originalImagePath) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    await Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit ? "Update Photo" : "Confirm Submission?",
      message: widget.isEdit
          ? "Are you sure you want to upload this new photo for the maintenance record?"
          : "You have uploaded the image. Do you want to submit it now?",
      onConfirm: () async {
        setState(() => _isLoading = true);

        try {
          final params = {
            'jsonKey1': "dailyComplianceData",
            'jsonData': _buildJsonData(),
            'filekeyname1': "file",
            "image1": receiptImage,
            'url': widget.isEdit
                ? NetworkUrl.editComplainesUrl
                : NetworkUrl.createComplainesUrl,
          };

          final response = widget.isEdit
              ? await ref.read(updateComplainesProvider(params).future)
              : await ref.read(addComplainesToAPiProvider(params).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (message != null && message.isNotEmpty) {
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getAllComplainesProvider);

            if (widget.isEdit) {
              NavUtil.navigateToPushScreen(
                  // ignore: use_build_context_synchronously
                  context,
                  const DailyCompalianceList());
            } else {
              // ignore: use_build_context_synchronously
              NavUtil.onBackPressed(context);
            }
          }
        } catch (e) {
          Utils.printLog("Error: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  Widget _buildImagePreview() {
    return receiptImage != null
        ? GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                context,
                ImagePreviewPage(imageUrls: [receiptImage!.path]),
              );
            },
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
             (receiptImage!.path.isEmpty) ?      editImage!.path :  receiptImage!.path.split('/').last,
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
                      ref.invalidate(selectedImageProvider);
                    },
                  ),
                ],
              ),
            ),
          )
        :  editImage!=null?    GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                context,
                ImagePreviewPage(imageUrls: [editImage!.path]),
              );
            },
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
             (receiptImage != null)
    ? receiptImage!.path.split('/').last
    : (editImage != null ? editImage!.path.split('/').last : ''),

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
                      setState(() => receiptImage = null   );
                      ref.invalidate(selectedImageProvider);
                      setState(() {
                        receiptImage = null ;
                        editImage=null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ): DottedBoxCaptureButton(
            onPressed: _captureReceipt,
            title: 'Max file size: 2 MB.',
            buttonText: 'Choose',
          );
  }

  Widget _buildActionButtons() {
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
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
                padding:
                    EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_12),
              ),
              onPressed: _submitData,
              child: Text(
                widget.isEdit ? 'Save Changes' : 'Submit',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildImagePreview(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildActionButtons(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
              ],
            ),
            if (_isLoading)
              Center(
                child: SizedBox(
                  height: Constant.CONTAINER_SIZE_200,
                  child: ColorLoader3(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
