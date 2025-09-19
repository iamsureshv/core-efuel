import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class SearchBarWidget extends ConsumerWidget {
  final String placeholder;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final Function()? onClear;

  const SearchBarWidget(
      {super.key,
      required this.placeholder,
      required this.controller,
      this.onChanged,
      this.onClear});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      controller: controller,
      onChanged: (value) {
        Utils.printLog("Value data : $value");
        onChanged?.call(value);
        ref.watch(searchQueryProvider.notifier).state = value;
      },
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
      decoration: InputDecoration(
        prefixIcon: IconButton(
          icon: SvgPicture.asset(
            ImageAndSvgUtils.SEARCH_SVG,
            color: Constant.BLACK_SECONDARY,
          ),
          onPressed: () {},
        ),
        suffixIcon: (controller.text.isNotEmpty)
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CLOSE_SVG,
                  color: Constant.BLACK_SECONDARY,
                ),
                onPressed: () {
                  onClear?.call();
                  onChanged?.call(controller.text);
                  controller.clear();
                  ref.invalidate(searchQueryProvider);
                },
              )
            : const SizedBox(),

        contentPadding: EdgeInsets.symmetric(
          vertical: Constant.SIZE_10,
        ),
        hintText: placeholder,
        hintStyle: AppStyles.customTextStyle(
          context,
          Constant.GREYISH_BLUE,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
        filled: true,
        fillColor: Constant.WHITE_PRIMARY,
        // Default Border
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
          borderSide: const BorderSide(
            color: Constant.BLACK_SECONDARY,
            width: 0.3,
          ),
        ),

        // Focused Border (When clicked)
        focusedBorder: OutlineInputBorder(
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
      ),
    );
  }
}
