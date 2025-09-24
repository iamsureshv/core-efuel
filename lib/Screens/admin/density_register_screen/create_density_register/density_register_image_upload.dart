import 'package:efuelsoft/common/app_imports.dart';

class ImageUploadSection extends ConsumerStatefulWidget {
  final String fuelType;
  final Map<String, List<File>> fuelTypeImages;
  final Function(String fuelType, Map<String, List<File>>) captureReceipt;
  final Function(VoidCallback fn) updateState;
  final BuildContext parentContext;

  const ImageUploadSection({
    required this.fuelType,
    required this.fuelTypeImages,
    required this.captureReceipt,
    required this.updateState,
    required this.parentContext,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<ImageUploadSection> createState() => _ImageUploadSectionState();
}

class _ImageUploadSectionState extends ConsumerState<ImageUploadSection> {
  @override
  Widget build(BuildContext context) {
    final images = widget.fuelTypeImages.putIfAbsent(widget.fuelType, () => []);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      decoration: AppStyles.cardContainerDecoration(widget.parentContext),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsUtil.IMAGE,
            style: AppStyles.customTextStyle(
              widget.parentContext,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          DottedBoxCaptureButton(
            onPressed: () =>
                widget.captureReceipt(widget.fuelType, widget.fuelTypeImages),
            title: StringsUtil.CAPTURE_UPLOAD_IMAGE,
            buttonText: StringsUtil.CAPTURE,
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          ...images.map((file) {
            return GestureDetector(
              onTap: () {
                NavUtil.navigateToPushScreen(
                  widget.parentContext,
                  ImagePreviewPage(imageUrls: [file]),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_12),
                margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
                decoration: BoxDecoration(
                  color: Constant.WHITE_SECONDARY,
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      child: SvgPicture.asset(
                          ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: Text(
                        file.path.split('/').last,
                        style: AppStyles.customTextStyle(
                          widget.parentContext,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),
                    Utils.buildPopupMenu(
                      context: widget.parentContext,
                      onRemove: () {
                        widget.updateState(() {
                          widget.fuelTypeImages[widget.fuelType]?.remove(file);
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
          SizedBox(height: Constant.CONTAINER_SIZE_14),
        ],
      ),
    );
  }
}
