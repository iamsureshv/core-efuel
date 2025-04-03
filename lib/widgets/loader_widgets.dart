import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 150,
        height: 150,
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                  child: SvgPicture.asset(
                ImageAndSvgUtils.HEART_BEAT,
                // gaplessPlayback: true,
              ))
            ],
          ),
        ),
      ),
    );
  }
}
