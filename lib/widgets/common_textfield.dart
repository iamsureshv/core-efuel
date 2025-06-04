import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';

class CommonTextFieldWidget extends ConsumerWidget {
  final String placeholder;
  final String? errorText;
  final TextEditingController controller;
  final Function(String) onChanged;
  final String? header;
  final bool isReadOnly;
  final bool isNumberEnable;
  final bool autoCapital;
  final int? maxLength;
  final int? maxLines;
  final bool isLastField;
  final bool obscureText;

  const CommonTextFieldWidget({
    super.key,
    required this.placeholder,
    this.errorText,
    required this.controller,
    required this.onChanged,
    this.header,
    this.isReadOnly = false,
    this.isNumberEnable = false,
    this.autoCapital = true,
    this.maxLength = 50,
    this.maxLines = 1,
    this.isLastField = false,
    this.obscureText = false,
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

          keyboardType:
              isNumberEnable ? TextInputType.number : TextInputType.text,
          textCapitalization: autoCapital
              ? TextCapitalization.sentences
              : TextCapitalization.none,
          inputFormatters: [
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
          enableInteractiveSelection:
              !isReadOnly, // disables copy/paste if needed
          focusNode:
              isReadOnly ? AlwaysDisabledFocusNode() : null, // 👈 prevent focus
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              vertical: Constant.CONTAINER_SIZE_10,
              horizontal: Constant.CONTAINER_SIZE_10,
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
                : Constant.WHITE_PRIMARY, // 👈 grey background
            errorText:
                (errorText?.trim().isNotEmpty ?? false) ? errorText : null,
            errorStyle: TextStyle(
              height: Constant.SIZE_00,
              fontSize: Constant.SIZE_00,
              color: Constant.transparent,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              borderSide: const BorderSide(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            focusedBorder: isReadOnly // 👈 no green border if readOnly
                ? OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    borderSide: const BorderSide(
                      color: Colors.transparent,
                      width: 0.0,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    borderSide: const BorderSide(
                      color: Constant.GREEN_PRIMARY,
                      width: 1.5,
                    ),
                  ),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                borderSide: const BorderSide(
                  color: Constant.BLACK_SECONDARY,
                  width: 0.2,
                )),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class AlwaysDisabledFocusNode extends FocusNode {
  @override
  bool get hasFocus => false;
}
