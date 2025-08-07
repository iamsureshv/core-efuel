import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ShiftStartBottomSheet extends ConsumerStatefulWidget {
  final String status;
  final String startDate;

  const ShiftStartBottomSheet({
    super.key,
    required this.status,
    required this.startDate,
  });

  @override
  ConsumerState<ShiftStartBottomSheet> createState() =>
      _ShiftStartBottomSheetState();
}

class _ShiftStartBottomSheetState extends ConsumerState<ShiftStartBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    _setCurrentDateAndMonth();

    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) setState(() {});
  }

  void _setCurrentDateAndMonth() {
    final now = DateTime.now();
    currentDate = DateFormat("dd-MM-yyyy HH:mm").format(now);
    currentMonth = DateFormat("MMMM-yyyy").format(now);
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildMainContainer(selectedImage),
          if (_isLoading)
            SizedBox(
              height: Constant.CONTAINER_SIZE_350,
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  Widget _buildMainContainer(File? selectedImage) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
        color: Constant.WHITE_PRIMARY,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            _buildTitle(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            _buildImageSection(selectedImage),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            _buildActionButtons(selectedImage),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Align(
      alignment: Alignment.topLeft,
      child: Text(
        widget.status == "Ongoing" ? 'Shift End' : 'Shift Start',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildImageSection(File? selectedImage) {
    return SizedBox(
      height: Constant.CONATAINER_SIZE_400,
      width: double.infinity,
      child: DottedBorder(
        color: Constant.GREEN_PRIMARY,
        strokeWidth: Constant.SIZE_01,
        dashPattern: [Constant.SIZE_10, Constant.SIZE_07],
        borderType: BorderType.RRect,
        radius: Radius.circular(Constant.CONTAINER_SIZE_12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
          child: selectedImage != null
              ? _buildImagePreview(selectedImage)
              : _buildSelfiePrompt(),
        ),
      ),
    );
  }

  Widget _buildImagePreview(File selectedImage) {
    return Stack(
      children: [
        Positioned.fill(child: Image.file(selectedImage, fit: BoxFit.cover)),
        Positioned(
          bottom: Constant.SIZE_10,
          left: Constant.SIZE_00,
          right: Constant.SIZE_00,
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_18),
            child: GestureDetector(
              onTap: () =>
                  ref.read(selectedImageProvider.notifier).removeImage(),
              child: _buildRemoveButton(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRemoveButton() {
    return Container(
      height: Constant.CONTAINER_SIZE_35,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
          SizedBox(width: Constant.SIZE_08),
          Text(
            "Remove",
            style: AppStyles.customTextStyle(
              context,
              Constant.RED_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelfiePrompt() {
    return Center(
      child: GestureDetector(
        onTap: () => _takePicture(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.status == "Ongoing"
                  ? 'Shift End with Selfie Verification'
                  : 'Shift Start with Selfie Verification',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                SizedBox(width: Constant.SIZE_05),
                Text(
                  "Take Selfie",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(File? selectedImage) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: _outlinedButtonStyle(),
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
        SizedBox(width: Constant.SIZE_08),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _handleSubmit(selectedImage),
            style: _elevatedButtonStyle(),
            child: Text(
              widget.status == "Ongoing" ? "Shift End" : 'Shift Start',
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _outlinedButtonStyle() => OutlinedButton.styleFrom(
        side: const BorderSide(color: Constant.GREEN_PRIMARY),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
        ),
        padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
      );

  ButtonStyle _elevatedButtonStyle() => ElevatedButton.styleFrom(
        backgroundColor: Constant.GREEN_PRIMARY,
        foregroundColor: Constant.WHITE_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
        ),
        padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
      );

  void _takePicture(BuildContext context) {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, isShowOnlyCamera: true,
        (croppedImage) {
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
    });
  }

  Future<void> _handleSubmit(File? selectedImage) async {
    if (selectedImage == null) {
      Utils.showToasts(
          "Please take selfie first", context, ToastGravity.CENTER);
      return;
    }

    final title = widget.status == "Ongoing"
        ? "Confirm Shift End?"
        : "Confirm Shift Start?";
    final message = widget.status == "Ongoing"
        ? "Are you sure you want to end the shift?"
        : "Are you sure you want to start the shift?";

    Utils.showCustomDialogueBox(
      context: context,
      title: title,
      message: message,
      onConfirm: () => _submitShift(selectedImage),
    );
  }

  Future<void> _submitShift(File selectedImage) async {
    if (mounted) setState(() => _isLoading = true);

    final params = {
      'jsonKeyName': "shift",
      'jsonData': _getShiftJsonData(),
      'filekeyname': "shiftSelfie",
      "selectedImage": selectedImage,
      'url': NetworkUrl.shiftStartAndEndUrl,
    };

    try {
      final response = await ref.read(addAndCloseShiftProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => Utils.showToasts(message, context, ToastGravity.CENTER),
        );
      }

      ref.invalidate(getShiftLitProvider);
      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      Utils.printLog('Error submitting shift: $e');
    }
  }

  Map<String, dynamic> _getShiftJsonData() {
    final lat = ref.watch(latitudeProvider);
    final long = ref.watch(longitudeProvider);

    return {
      "userId": loginUserId,
      "shiftStart":
          widget.status == "Starting" ? currentDate : widget.startDate,
      "shiftEnd": widget.status == "Ongoing" ? currentDate : null,
      "action": widget.status == "Starting" ? "START" : "END",
      "status": "PRESENT",
      "month": currentMonth,
      "petrolPumpId": petrolPumpId,
      "location": {
        "latitude": lat.toString(),
        "longitude": long.toString(),
      },
    };
  }
}
