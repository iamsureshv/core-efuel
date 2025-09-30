import 'dart:io';

import 'package:efuelsoft/utility/constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/**
 * class AppStyles
 * Copy right @Ksnalabs
 * to store the common styles for all the screen
 * */
class AppStyles {
  static TextStyle customUnderLinedTextStyle(
    BuildContext context,
    Color color,
    FontWeight fontWeight,
    double fontSize,
  ) {
    return GoogleFonts.outfit(
      color: color,
      fontWeight: fontWeight,
      fontSize: Platform.isIOS ? fontSize : fontSize - 2,
      decoration: TextDecoration.underline,
      decorationColor: color,
      decorationThickness: 1.2,
      height: 1.5,
    );
  }

  // static TextStyle customUnderLinedTextStyle(BuildContext context, Color color,
  //     FontWeight fontWeight, double fontSize) {
  //   return GoogleFonts.outfit(
  //     color: color,
  //     fontWeight: fontWeight,
  //     fontSize: (Platform.isIOS) ? fontSize : fontSize - 2,
  //     decoration: TextDecoration.underline,
  //   );
  // }

  static TextStyle customTextStyle(BuildContext context, Color color,
      FontWeight fontWeight, double fontSize) {
    if (Platform.isIOS) {
      return GoogleFonts.outfit(
        color: color,
        fontWeight: fontWeight,
        fontSize: fontSize,
      );
    } else if (Platform.isAndroid) {
      return GoogleFonts.outfit(
        color: color,
        fontWeight: fontWeight,
        fontSize: fontSize - 2,
      );
    } else {
      return GoogleFonts.outfit(
        color: color,
        fontWeight: fontWeight,
        fontSize: fontSize,
      );
    }
  }

  static BoxDecoration loginContainer(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_01),
          Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_01)
        ],
      ),
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
      boxShadow: [
        BoxShadow(
          color: Constant.grey.withOpacity(Constant.SIZE_005),
          spreadRadius: Constant.SIZE_06,
          blurRadius: Constant.SIZE_10,
          offset: Offset(Constant.SIZE_01, Constant.SIZE_04),
        ),
      ],
    );
  }

  static BoxDecoration listCardHeaderContainerDecoration(BuildContext context) {
    return BoxDecoration(
      color: Constant.GREEN_SECONDARY,
      borderRadius: BorderRadius.circular(Constant.SIZE_06),
      boxShadow: [
        BoxShadow(
          color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
          blurRadius: Constant.SIZE_02,
        ),
      ],
    );
  }

  static BoxDecoration listCardContainerDecoration(BuildContext context) {
    return BoxDecoration(
      color: Constant.WHITE_PRIMARY,
      borderRadius: BorderRadius.circular(Constant.SIZE_08),
      boxShadow: [
        BoxShadow(
          color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
          blurRadius: Constant.SIZE_02,
        ),
      ],
    );
  }

  static BoxDecoration footerTopElevation() {
    return BoxDecoration(
      color: Constant.WHITE_SECONDARY,
      borderRadius: BorderRadius.circular(0),
      boxShadow: [
        BoxShadow(
          color: Constant.BLACK_PRIMARY.withOpacity(0.1),
          spreadRadius: 3,
          blurRadius: 8,
          offset: Offset(0, -4),
        ),
      ],
    );
  }

  static BoxDecoration cardContainerDecoration(BuildContext context) {
    return BoxDecoration(
      color: Constant.WHITE_PRIMARY,
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
      boxShadow: [
        BoxShadow(
          color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
          blurRadius: Constant.SIZE_02,
        ),
      ],
    );
  }

  static ButtonStyle alertBoxButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Constant.GREEN_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_35,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

  static ButtonStyle alertDeleteBoxButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Constant.RED_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_24,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

  static ButtonStyle errorOutlineButtonStyle() {
    return OutlinedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
      side: const BorderSide(
        color: Constant.RED_PRIMARY,
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_35,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

  static ButtonStyle outlineButtonStyle() {
    return OutlinedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_10),
      ),
      side: const BorderSide(
        color: Constant.GREEN_PRIMARY,
        //  width: 2.0,
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_35,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }
}
