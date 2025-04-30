import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';

class DottedBoxCaptureButton extends ConsumerStatefulWidget {
  const DottedBoxCaptureButton(
      {super.key,
      required this.onPressed,
      required this.title,
      required this.buttonText});

  final Future<void> Function() onPressed;
  final String title;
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
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.UPLOAD_SVG,
              color: Constant.BLACK_SECONDARY,
              height: 30,
              width: 30,
            ),
            const SizedBox(height: 12),

            Text(
              widget.title,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // OutlinedButton.icon(
            //   onPressed: widget.onPressed,
            //   icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
            //   label: Text(
            //     widget.buttonText,
            //     style: AppStyles.customTextStyle(
            //         context,
            //         Constant.GREEN_PRIMARY,
            //         Constant.FONT_WEIGHT_500,
            //         Constant.CONTAINER_SIZE_14),
            //   ),
            //   style: AppStyles.outlineButtonStyle(),
            // )

            Center(
              child: GestureDetector(
                onTap: widget.onPressed,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius: BorderRadius.circular(10),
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
                          FontWeight.w500,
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
