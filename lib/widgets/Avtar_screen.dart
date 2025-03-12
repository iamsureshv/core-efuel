
import 'package:efuelsoft/utility/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class AvatarScreen extends StatelessWidget {
  const AvatarScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Constant.WHITE_PRIMARY, Constant.WHITE_PRIMARY],
        ),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.grey.withOpacity(Constant.SIZE_01),
        //     spreadRadius: Constant.SIZE_01,
        //     blurRadius: Constant.SIZE_05,
        //   ),
        // ],
      ),
      child: ClipOval(
        child: SizedBox.fromSize(
          // size:
          //     Size.fromRadius(Constant.CONTAINER_SIZE_50),
          child: Container(
            alignment: Alignment.center,
            child: Image.asset("assets/Ellipse 15.png"),
          ),
        ),
      ),
    );
  }
}