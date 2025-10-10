import 'package:efuelsoft/common/app_imports.dart';

class DottedBoxCaptureButton extends ConsumerStatefulWidget {
  const DottedBoxCaptureButton(
      {super.key,
      required this.onPressed,
      required this.title,
      this.subtitle,
      required this.buttonText});

  final Future<void> Function() onPressed;
  final String title;
  final String? subtitle;
  final String buttonText;
  @override
  ConsumerState<DottedBoxCaptureButton> createState() =>
      _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState
    extends ConsumerState<DottedBoxCaptureButton> {
  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: Constant.SIZE_01,
      dashPattern: [Constant.SIZE_06, Constant.SIZE_03],
      borderType: BorderType.RRect,
      radius: Radius.circular(Constant.CONTAINER_SIZE_12),
      child: Container(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.UPLOAD_SVG,
              color: Constant.BLACK_SECONDARY,
              height: Constant.CONTAINER_SIZE_30,
              width: Constant.CONTAINER_SIZE_30,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            Text(
              widget.title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
              Text(
                widget.subtitle ?? "",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
                textAlign: TextAlign.center,
              ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            Center(
              child: GestureDetector(
                onTap: widget.onPressed,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: Constant.SIZE_07),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        widget.buttonText,
                        textAlign: TextAlign.center,
                        style: AppStyles.customTextStyle(
                          context,
                          const Color(0xFF268F5D),
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
