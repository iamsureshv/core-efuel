// import 'package:efuelsoft/common/app_imports.dart';

// class CommonTextFieldWidget extends ConsumerWidget {
//   final String? placeholder;
//   final String? errorText;
//   final TextEditingController controller;
//   final Function(String)? onChanged;
//   final String? header;
//   final bool isReadOnly;
//   final bool isNumberEnable;
//   final bool autoCapital;
//   final int? maxLength;
//   final int? maxLines;
//   final bool isLastField;
//   final bool obscureText;
//   final VoidCallback? onToggleObscureText;
//   final VoidCallback? onEditingComplete;
//   final bool isPasswordField;
//   final bool isTransparent;
//   final bool isDecimalEnable;
//   final bool isDecimal;
//   final bool showErrorText;
//   final FocusNode? focusNode;
//   const CommonTextFieldWidget(
//       {super.key,
//       this.placeholder,
//       this.focusNode,
//       this.errorText,
//       required this.controller,
//       this.onChanged,
//       this.isDecimal=false,
//       this.onEditingComplete,
//       this.header,
//       this.isReadOnly = false,
//       this.isNumberEnable = false,
//       this.autoCapital = true,
//       this.maxLength = 50,
//       this.maxLines = 1,
//       this.isLastField = false,
//       this.obscureText = false,
//       this.onToggleObscureText,
//       this.isPasswordField = false,
//       this.isTransparent = false,
//       this.isDecimalEnable = false,
//       this.showErrorText = false});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (header != null && header!.isNotEmpty)
//           Padding(
//             padding: EdgeInsets.only(bottom: Constant.SIZE_05),
//             child: Text(
//               header!,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//         TextField(
//           controller: controller,
//           readOnly: isReadOnly,
//           enabled: true,
//           maxLines: maxLines,
//           textInputAction: Utils.isiOSDevice
//               ? TextInputAction.done
//               : isLastField
//                   ? TextInputAction.done
//                   : TextInputAction.next,
                 
            
//           keyboardType:
//           isDecimal ? TextInputType.numberWithOptions(decimal: isDecimal) :
//            isDecimalEnable
//               ? TextInputType.numberWithOptions(decimal: isDecimalEnable)
//               : isNumberEnable
//                   ? TextInputType.number
//                   : TextInputType.text,
//           textCapitalization: autoCapital
//               ? TextCapitalization.sentences
//               : TextCapitalization.none,
//           inputFormatters: [
//            if (isDecimal) DecimalTextInputFormatter(decimalRange: 3),
// //             FilteringTextInputFormatter.allow(
// //   RegExp(r'^\d+(\.\d{0,3})?$'),
// // ),
//             FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
//             // if (isDecimalEnable)
//             //   AllowInitialNegativeFormatter(decimalDigits: 3)
//             // else
//              if (isNumberEnable)
//               FilteringTextInputFormatter.digitsOnly,
//             LengthLimitingTextInputFormatter(maxLength),
//           ],
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             Constant.FONT_WEIGHT_400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//                  // maxLengthEnforcement: MaxLengthEnforcement.none,
//           enableInteractiveSelection: !isReadOnly,
//           focusNode: isReadOnly ? AlwaysDisabledFocusNode() : focusNode,
//           obscureText: obscureText,
//           decoration: InputDecoration(
//             contentPadding: EdgeInsets.symmetric(
//               vertical: Constant.SIZE_10,
//               horizontal: Constant.SIZE_10,
//             ),
//             hintText: placeholder,
//             hintStyle: AppStyles.customTextStyle(
//               context,
//               Constant.GREYISH_BLUE,
//               Constant.FONT_WEIGHT_400,
//               Constant.CONTAINER_SIZE_14,
//             ),
            
//             filled: true,
//             fillColor: isReadOnly
//                 ? Colors.grey.shade200
//                 : isTransparent
//                     ? Constant.transparent
//                     : Constant.WHITE_PRIMARY,
//             errorText:
//                 (errorText?.trim().isNotEmpty ?? false) ? errorText : null,
//             errorStyle: showErrorText
//                 ? TextStyle(
//                     fontSize: Constant.SIZE_10,
//                     color: Constant.RED_PRIMARY,
//                   )
//                 : TextStyle(
//                     fontSize: Constant.SIZE_00,
//                     color: Constant.transparent,
//                   ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(Constant.SIZE_10),
//               borderSide: const BorderSide(
//                 color: Constant.BLACK_SECONDARY,
//                 width: 0.3,
//               ),
//             ),
//             focusedBorder: isReadOnly
//                 ? OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                     borderSide: const BorderSide(
//                       color: Constant.transparent,
//                       width: 0.0,
//                     ),
//                   )
//                 : OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                     borderSide: const BorderSide(
//                       color: Constant.GREEN_PRIMARY,
//                       width: 1.5,
//                     ),
//                   ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(Constant.SIZE_10),
//               borderSide: const BorderSide(
//                 color: Constant.BLACK_SECONDARY,
//                 width: 0.2,
//               ),
//             ),
//             suffixIcon: isPasswordField
//                 ? IconButton(
//                     icon: SvgPicture.asset(
//                       obscureText
//                           ? ImageAndSvgUtils.EYE_CLOSE_SVG
//                           : ImageAndSvgUtils.EYE_OPEN_SVG,
//                       color: Constant.BLACK_SECONDARY,
//                     ),
//                     onPressed: onToggleObscureText,
//                   )
//                 : null,
//           ),
//           onChanged: onChanged,
//           onEditingComplete: onEditingComplete,
//         ),
//       ],
//     );
//   }
// }




// class DecimalTextInputFormatter extends TextInputFormatter {
//   final int decimalRange;

//   DecimalTextInputFormatter({required this.decimalRange});

//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     final text = newValue.text;

//     if (text.isEmpty) return newValue;

//     if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) {
//       return oldValue;
//     }

//     if ('.'.allMatches(text).length > 1) {
//       return oldValue;
//     }

//     if (text.contains('.')) {
//       final parts = text.split('.');
//       if (parts[1].length > decimalRange) {
//         return oldValue;
//       }
//     }

//     return newValue; 
//   }
// }


// class AllowInitialNegativeFormatter extends TextInputFormatter {
//   final int decimalDigits;

//   AllowInitialNegativeFormatter({this.decimalDigits = 3});

//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     final text = newValue.text;

//     // Allow empty input
//     if (text.isEmpty) return newValue;

//     // Allow just '-'
//     if (text == '-') return newValue;

//     // Disallow inserting '-' if number already exists
//     if (text.contains('-') && !text.startsWith('-')) return oldValue;

//     // Allow only one '-' at the beginning
//     if (text.indexOf('-') > 0) return oldValue;

//     // Regex: optional minus, digits, optional decimal
//     // final regex =
//     //     RegExp(r'^-?\d*(\.\d{0,' + decimalDigits.toString() + r'})?$');
//     final regex =
//     RegExp(r'^-?\d+(\.\d{1,' + decimalDigits.toString() + r'})?$');

//     if (!regex.hasMatch(text)) return oldValue;

//     return newValue;
//   }
// }

// class AlwaysDisabledFocusNode extends FocusNode {
//   @override
//   bool get hasFocus => false;
// }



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
  final VoidCallback? onEditingComplete;
  final bool isPasswordField;
  final bool isTransparent;
  final bool isDecimalEnable;
  final bool isDecimal;
  final bool showErrorText;
  final bool allowNegative;
  final FocusNode? focusNode;

  const CommonTextFieldWidget({
    super.key,
    this.placeholder,
    this.focusNode,
    this.errorText,
    required this.controller,
    this.onChanged,
    this.isDecimal = false,
    this.onEditingComplete,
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
    this.showErrorText = false,
    this.allowNegative = false,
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
          textInputAction: Utils.isiOSDevice
              ? TextInputAction.done
              : isLastField
                  ? TextInputAction.done
                  : TextInputAction.next,
          keyboardType: isDecimal
              ? TextInputType.numberWithOptions(
                  decimal: true, signed: allowNegative)
              : isDecimalEnable
                  ? TextInputType.numberWithOptions(decimal: isDecimalEnable)
                  : isNumberEnable
                      ? TextInputType.number
                      : TextInputType.text,
          textCapitalization: autoCapital
              ? TextCapitalization.sentences
              : TextCapitalization.none,
          inputFormatters: [
            if (isDecimal)
              DecimalTextInputFormatter(
                decimalRange: 3,
                allowNegative: allowNegative,
              ),
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
            if (isNumberEnable) FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
          enableInteractiveSelection: !isReadOnly,
          focusNode: isReadOnly ? AlwaysDisabledFocusNode() : focusNode,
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
            errorStyle: showErrorText
                ? TextStyle(
                    fontSize: Constant.SIZE_10,
                    color: Constant.RED_PRIMARY,
                  )
                : TextStyle(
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
            focusedBorder: isReadOnly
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
          onEditingComplete: onEditingComplete,
        ),
      ],
    );
  }
}


class DecimalTextInputFormatter extends TextInputFormatter {
  final int decimalRange;
  final bool allowNegative;

  DecimalTextInputFormatter({
    required this.decimalRange,
    this.allowNegative = false,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.isEmpty) return newValue;

    // Allow just '-' only if negative is permitted
    if (text == '-') {
      return allowNegative ? newValue : oldValue;
    }

    // Reject '-' anywhere other than the start
    if (text.contains('-') && !text.startsWith('-')) return oldValue;

    // Reject multiple '-'
    if (text.indexOf('-') != text.lastIndexOf('-')) return oldValue;

    // If negative not allowed but '-' is present, reject
    if (!allowNegative && text.contains('-')) return oldValue;

    // Only digits, optional leading '-' (if allowed), optional single '.'
    final regex = allowNegative
        ? RegExp(r'^-?\d*\.?\d*$')
        : RegExp(r'^\d*\.?\d*$');

    if (!regex.hasMatch(text)) return oldValue;

    if ('.'.allMatches(text).length > 1) return oldValue;

    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts[1].length > decimalRange) return oldValue;
    }

    return newValue;
  }
}


class AllowInitialNegativeFormatter extends TextInputFormatter {
  final int decimalDigits;

  AllowInitialNegativeFormatter({this.decimalDigits = 3});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.isEmpty) return newValue;

    if (text == '-') return newValue;

    if (text.contains('-') && !text.startsWith('-')) return oldValue;

    if (text.indexOf('-') > 0) return oldValue;

    final regex =
        RegExp(r'^-?\d+(\.\d{1,' + decimalDigits.toString() + r'})?$');

    if (!regex.hasMatch(text)) return oldValue;

    return newValue;
  }
}


class AlwaysDisabledFocusNode extends FocusNode {
  @override
  bool get hasFocus => false;
}
