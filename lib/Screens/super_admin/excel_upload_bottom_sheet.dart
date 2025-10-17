import 'package:efuelsoft/common/app_imports.dart';

class ExcelUploadBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const ExcelUploadBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<ExcelUploadBottomSheet> createState() =>
      _ExcelUploadBottomSheetState();
}

class _ExcelUploadBottomSheetState
    extends ConsumerState<ExcelUploadBottomSheet> {
  File? excelFile;
  bool _isLoading = false;

  Future<void> _pickExcelFile() async {
    setState(() => _isLoading = true);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xls', 'xlsx'],
    );

    if (result != null && result.files.single.path != null) {
      final pickedFile = File(result.files.single.path!);
      setState(() {
        excelFile = pickedFile;
        _isLoading = false;
      });
      ref.read(selectedImageProvider.notifier).setImage(pickedFile);
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
        Utils.showToasts("No file selected", context, ToastGravity.BOTTOM);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildUploadContent(),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: const Center(
                child: ColorLoader3(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUploadContent() {
    return Padding(
      padding: EdgeInsets.fromLTRB(Constant.CONTAINER_SIZE_16, Constant.SIZE_10,
          Constant.CONTAINER_SIZE_16, Constant.SIZE_00),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildHeader(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            excelFile != null ? _buildFilePreview() : _buildDottedUpload(),
            SizedBox(height: Constant.CONTAINER_SIZE_30),
            _buildActionButtons(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() => Text(
        widget.header,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      );

  Widget _buildFilePreview() => Container(
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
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
                excelFile!.path.split('/').last,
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
                setState(() => excelFile = null);
                ref.invalidate(selectedImageProvider);
              },
            ),
          ],
        ),
      );

  Widget _buildDottedUpload() => DottedBoxCaptureButton(
        onPressed: _pickExcelFile,
        title: StringsUtil.EXCEL_FILE_WARNING_LABEL,
        buttonText: StringsUtil.UPLOAD_EXCEL_LABEL,
      );

  Widget _buildActionButtons() => Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () => NavUtil.onBackPressed(context),
              child: Text(StringsUtil.CANCEL_TEXT,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  )),
            ),
          ),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
            child: ElevatedButton(
              style: AppStyles.alertBoxButtonStyle(),
              //  ElevatedButton.styleFrom(
              //   backgroundColor: Constant.GREEN_PRIMARY,
              //   foregroundColor: Constant.WHITE_PRIMARY,
              //   shape: RoundedRectangleBorder(
              //     borderRadius: BorderRadius.circular(Constant.SIZE_10),
              //   ),
              //   padding: EdgeInsets.symmetric(
              //       horizontal: Constant.CONTAINER_SIZE_35,
              //       vertical: Constant.CONTAINER_SIZE_12),
              // ),
              onPressed: excelFile != null
                  ? () {
                      NavUtil.navigateToPushScreen(
                          context, PreviewUploadedDetails(file: excelFile));
                    }
                  : null,
              child: Text(
                StringsUtil.CONTINUE_LABEL,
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
