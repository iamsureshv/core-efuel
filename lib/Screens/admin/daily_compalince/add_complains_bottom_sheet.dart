import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';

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
  String? originalImagePath;
  String? receiptImageFile;
  late final ImagePicker picker = ImagePicker();

  int loginUserId = 0;
  int petrolPumpId = 0;
  int complainesId = 0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initUserData();
    if (widget.isEdit) _initEditData();
  }

  Future<void> _initUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  void _initEditData() async {
    final imagePath = widget.data?.toiletMaintannce?.fileName ?? '';
    final base64Image = widget.data?.toiletMaintannce?.image ?? '';
    complainesId = widget.data?.id ?? 0;
    originalImagePath = imagePath;

    if (base64Image.isNotEmpty && imagePath.isNotEmpty) {
      final file = await _base64ToFile(base64Image, imagePath);
      setState(() {
        receiptImage = file;
      });
      ref.read(selectedImageProvider.notifier).setImage(file);
    }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  Future<void> _captureReceipt() async {
    Utils.takePicture(context, picker, (croppedImage) {
      setState(() {
        receiptImage = File(croppedImage.path);
        ref.read(selectedImageProvider.notifier).setImage(receiptImage!);
      });
    });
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
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getAllComplainesProvider);

            if (widget.isEdit) {
              NavUtil.navigateToPushScreen(
                  context, const DailyCompalianceList());
            } else {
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
                ImagePreviewPage(imageUrls: [receiptImage!]),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Constant.WHITE_SECONDARY,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image, color: Colors.black54),
                  const SizedBox(width: 10),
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
                      ref.invalidate(selectedImageProvider);
                    },
                  ),
                ],
              ),
            ),
          )
        : DottedBoxCaptureButton(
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
            height: 48,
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
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff06883E),
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 24),
                _buildImagePreview(),
                const SizedBox(height: 24),
                _buildActionButtons(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Center(
            child: SizedBox(
              height: 220,
              child: ColorLoader3(),
            ),
          ),
      ],
    );
  }
}
 