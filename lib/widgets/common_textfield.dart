import 'package:efuelsoft/common/app_imports.dart';

class CommonTextFieldWidget extends ConsumerWidget {
  final String? placeholder;
  final String? errorText;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? header;
  final bool isReadOnly;
  final bool isNumberEnable;
  final bool autoCapital;
  final int? maxLength;
  final int? maxLines;
  final bool isLastField;
  final bool obscureText;
  final VoidCallback? onToggleObscureText;
  final bool isPasswordField;
  final bool isTransparent;
  final bool isDecimalEnable;

  const CommonTextFieldWidget({
    super.key,
    this.placeholder,
    this.errorText,
    required this.controller,
    this.onChanged,
    this.header,
    this.isReadOnly = false,
    this.isNumberEnable = false,
    this.autoCapital = true,
    this.maxLength = 50,
    this.maxLines = 1,
    this.isLastField = false,
    this.obscureText = false,
    this.onToggleObscureText,
    this.isPasswordField = false,
    this.isTransparent = false,
    this.isDecimalEnable = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null && header!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: Constant.SIZE_05),
            child: Text(
              header!,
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
          readOnly: isReadOnly,
          enabled: true,
          maxLines: maxLines,
          textInputAction:
              isLastField ? TextInputAction.done : TextInputAction.next,
          keyboardType: isDecimalEnable
              ? TextInputType.numberWithOptions(decimal: isDecimalEnable)
              : isNumberEnable
                  ? TextInputType.number
                  : TextInputType.text,
          textCapitalization: autoCapital
              ? TextCapitalization.sentences
              : TextCapitalization.none,
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
            if (isDecimalEnable)
              AllowInitialNegativeFormatter(decimalDigits: 3)
            else if (isNumberEnable)
              FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],

          // inputFormatters: [
          //   FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
          //   if (isDecimalEnable)
          //     NegativeOnceDecimalInputFormatter(decimalDigits: 3)
          //   else if (isNumberEnable)
          //     FilteringTextInputFormatter.digitsOnly,
          //   LengthLimitingTextInputFormatter(maxLength),
          // ],

          // inputFormatters: [
          //   FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
          //   if (isDecimalEnable)
          //     FilteringTextInputFormatter.allow(
          //       RegExp(r'^-?(\d+)?(\.\d{0,3})?$'),
          //     )
          //   else if (isNumberEnable)
          //     FilteringTextInputFormatter.digitsOnly,
          //   LengthLimitingTextInputFormatter(maxLength),
          // ],
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
          enableInteractiveSelection: !isReadOnly,
          focusNode: isReadOnly ? AlwaysDisabledFocusNode() : null,
          obscureText: obscureText,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              vertical: Constant.SIZE_10,
              horizontal: Constant.SIZE_10,
            ),
            hintText: placeholder,
            hintStyle: AppStyles.customTextStyle(
              context,
              Constant.GREYISH_BLUE,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: isReadOnly
                ? Colors.grey.shade200
                : isTransparent
                    ? Constant.transparent
                    : Constant.WHITE_PRIMARY,
            errorText:
                (errorText?.trim().isNotEmpty ?? false) ? errorText : null,
            errorStyle: TextStyle(
              height: Constant.SIZE_00,
              fontSize: Constant.SIZE_00,
              color: Constant.transparent,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              borderSide: const BorderSide(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            focusedBorder: isReadOnly // 👈 no green border if readOnly
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                    borderSide: const BorderSide(
                      color: Constant.transparent,
                      width: 0.0,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                    borderSide: const BorderSide(
                      color: Constant.GREEN_PRIMARY,
                      width: 1.5,
                    ),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              borderSide: const BorderSide(
                color: Constant.BLACK_SECONDARY,
                width: 0.2,
              ),
            ),
            suffixIcon: isPasswordField
                ? IconButton(
                    icon: SvgPicture.asset(
                      obscureText
                          ? ImageAndSvgUtils.EYE_CLOSE_SVG
                          : ImageAndSvgUtils.EYE_OPEN_SVG,
                      color: Constant.BLACK_SECONDARY,
                    ),
                    onPressed: onToggleObscureText,
                  )
                : null,
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// import 'package:flutter/services.dart';

class AllowInitialNegativeFormatter extends TextInputFormatter {
  final int decimalDigits;

  AllowInitialNegativeFormatter({this.decimalDigits = 3});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Allow empty input
    if (text.isEmpty) return newValue;

    // Allow just '-'
    if (text == '-') return newValue;

    // Disallow inserting '-' if number already exists
    if (text.contains('-') && !text.startsWith('-')) return oldValue;

    // Allow only one '-' at the beginning
    if (text.indexOf('-') > 0) return oldValue;

    // Regex: optional minus, digits, optional decimal
    final regex =
        RegExp(r'^-?\d*(\.\d{0,' + decimalDigits.toString() + r'})?$');

    if (!regex.hasMatch(text)) return oldValue;

    return newValue;
  }
}


class AlwaysDisabledFocusNode extends FocusNode {
  @override
  bool get hasFocus => false;
}

// class NegativeOnceDecimalInputFormatter extends TextInputFormatter {
//   final int decimalDigits;

//   NegativeOnceDecimalInputFormatter({this.decimalDigits = 3});

//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     final text = newValue.text;

//     // Allow empty
//     if (text.isEmpty) return newValue;

//     // Allow only initial negative sign
//     if (text == '-') return newValue;

//     // Check if '-' is inserted after digits -> reject
//     if (text.substring(1).contains('-')) return oldValue;

//     // Only allow one '-' at the beginning
//     if (text.startsWith('-') && text.indexOf('-') > 0) return oldValue;

//     // Regex for valid decimal number with optional leading '-'
//     final regex = RegExp('^-?\\d{0,10}(\\.\\d{0,$decimalDigits})?\$');

//     if (!regex.hasMatch(text)) return oldValue;

//     return newValue;
//   }
// }
