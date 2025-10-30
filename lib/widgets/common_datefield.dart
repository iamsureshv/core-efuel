import 'package:efuelsoft/common/app_imports.dart';

class CommonDateFieldWidget extends ConsumerWidget {
  final String? errorText;
  final TextEditingController controller;
  final Function(String) onTaped;
  final String? header;
  final bool isTransparent;
  final bool isEditable;
  final bool showHeader;
  final String? plaseHolderFormat;

  const CommonDateFieldWidget({
    super.key,
    this.errorText,
    required this.controller,
    required this.onTaped,
    this.header,
    this.isTransparent = false,
    this.plaseHolderFormat = "HH mmmm ss",
    this.isEditable = false,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null && header!.isNotEmpty && showHeader)
          Padding(
            padding: EdgeInsets.only(bottom: Constant.SIZE_05),
            child: Text(
              header ?? "",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        TextField(
          controller: controller,
          readOnly: true,
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
          ],
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: Constant.BLACK_SECONDARY,
                height: 18.8,
                width: Constant.CONTAINER_SIZE_15,
              ),
              onPressed: () => onTaped(header ?? ""),
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: Constant.SIZE_10,
              horizontal: Constant.SIZE_10,
            ),
            hintText: header == "Time" ? "HH:mm:ss" : "DD/MM/YYYY",
            hintStyle: AppStyles.customTextStyle(
              context,
              Constant.GREYISH_BLUE,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor:
                isTransparent ? Constant.transparent : Constant.WHITE_PRIMARY,
            errorText:
                (errorText?.trim().isNotEmpty ?? false) ? errorText : null,
            errorStyle: TextStyle(
              fontSize: Constant.SIZE_00,
              color: Constant.transparent,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                Constant.SIZE_10,
              ),
              borderSide: const BorderSide(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                Constant.SIZE_10,
              ),
              borderSide: const BorderSide(
                color: Constant.GREEN_PRIMARY,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                Constant.SIZE_10,
              ),
              borderSide: const BorderSide(
                color: Constant.BLACK_SECONDARY,
                width: 0.2,
              ),
            ),
          ),
          onTap: () => isEditable ? null : onTaped(header ?? ""),
        ),
      ],
    );
  }
}
