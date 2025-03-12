// import 'package:efuelsoft/utility/size_and_color_utility.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/**
 * class AppStyles
 * Copy right @Ksnalabs
 * to store the styles ..
 * reused every where not creating again and again.
 * */
class AppStyles {
  static TextStyle heading1(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.04,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w600,
      color: Constant.BLACK_PRIMARY,
    );
  }

  static TextStyle dashboardFont(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.035,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w600,
      color: Constant.BLACK_PRIMARY,
    );
  }

  static TextStyle dashboardFontText(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.035,
      fontStyle: FontStyle.normal,
      //fontWeight: FontWeight.bold,
      color: Constant.WHITE_PRIMARY,
    );
  }

  static TextStyle broadText(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.05,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w600,
      color: Constant.BLACK_PRIMARY,
    );
  }

  static TextStyle buttonText(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: 16,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w500,
      color: Constant.BLACK_PRIMARY,
    );
  }

  static TextStyle heading2(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.03,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w500,
      color: Constant.containerColor,
    );
  }

  static TextStyle heading(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.05,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.bold,
      color: Constant.BLACK_PRIMARY,
    );
  }

  static TextStyle subheading(BuildContext context) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: MediaQuery.of(context).size.width * 0.04,
      fontStyle: FontStyle.normal,
      fontWeight: FontWeight.w600,
      color: Constant.BLACK_PRIMARY.withOpacity(0.7),
    );
  }

  static LinearGradient appColor() {
    return LinearGradient(
      colors: [
        Color.fromRGBO(204, 16, 66, 0.05), // rgba(204, 16, 66, 0.05)
        Color.fromRGBO(0, 104, 165, 0.05), // rgba(0, 104, 165, 0.05)
      ],
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    );
  }

  static TextStyle textHeaderStyle(BuildContext context) {
    return GoogleFonts.outfit(
      fontSize: 24,
      color: Constant.BLACK_PRIMARY,
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle textStyle(BuildContext context) {
    return GoogleFonts.outfit(
      color: Constant.BLACK_PRIMARY,
      fontWeight: FontWeight.w400,
      fontSize: Constant.CONTAINER_SIZE_14,
    );
  }

  static TextStyle customTextStyle(BuildContext context, Color color,
      FontWeight fontWeight, double fontSize) {
    return GoogleFonts.outfit(
      color: color,
      fontWeight: fontWeight,
      fontSize: fontSize,
    );
  }

  static TextStyle customUnderLinedTextStyle(BuildContext context, Color color,
      FontWeight fontWeight, double fontSize) {
    return GoogleFonts.outfit(
      color: color,
      fontWeight: fontWeight,
      fontSize: fontSize,
      decoration: TextDecoration.underline,
    );
  }

  static TextStyle placeholder(BuildContext context) {
    return GoogleFonts.outfit(
      color: const Color(0xFFC6C6C6),
      fontWeight: FontWeight.w400,
      fontSize: Constant.CONTAINER_SIZE_14,
    );
  }

  static TextStyle forgotPasswordText(BuildContext context) {
    return GoogleFonts.outfit(
      fontSize: 14,
      color: const Color(0xFF007A4D),
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle whiteNormalText(BuildContext context) {
    return GoogleFonts.outfit(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    );
  }

  static TextStyle whiteSubText(BuildContext context) {
    return GoogleFonts.outfit(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
  }

  static TextStyle whiteHeadText(BuildContext context) {
    return GoogleFonts.outfit(
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle errorTextStyle(BuildContext context) {
    return GoogleFonts.outfit(
      color: Colors.red,
      fontWeight: FontWeight.w400,
      fontSize: Constant.CONTAINER_SIZE_14,
    );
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
          spreadRadius: Constant.SIZE_02,
          blurRadius: Constant.SIZE_05,
          offset: Offset(Constant.SIZE_01, Constant.SIZE_04),
        ),
      ],
    );
  }

  static BoxDecoration decoration(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Constant.WHITE_PRIMARY, Constant.WHITE_PRIMARY],
      ),
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
      boxShadow: [
        BoxShadow(
          color: Constant.grey.withOpacity(Constant.SIZE_005),
          // spreadRadius: Constant.SIZE_01,
          // blurRadius: Constant.SIZE_03,
          // offset: Offset(Constant.SIZE_01, Constant.SIZE_04),
        ),
      ],
    );
  }

  static TextStyle customStyle(
      double fontSize, Color colorName, FontWeight fontWeight) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: colorName,
    );
  }

  static BoxDecoration listCardHeaderContainerDecoration(BuildContext context) {
    return BoxDecoration(
      color: const Color(0xFFEAF7F1),
      borderRadius: BorderRadius.circular(Constant.SIZE_06), // Rounded corners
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
      color: Constant.WHITE_PRIMARY, // Background color passed dynamically
      borderRadius: BorderRadius.circular(Constant.SIZE_06), // Rounded corners
      boxShadow: [
        BoxShadow(
          color: Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
          blurRadius: Constant.SIZE_02,
        ),
      ],
    );
  }

  static BoxDecoration listContainerDecoration(
    BuildContext context, {
    required Color color,
    Color shadowColor = Colors.black,
  }) {
    return BoxDecoration(
      color: Constant.WHITE_PRIMARY, // Background color passed dynamically
      borderRadius: BorderRadius.circular(Constant.SIZE_08), // Rounded corners
      boxShadow: [
        BoxShadow(
          color: Constant.WHITE_PRIMARY, // Shadow color with transparency
          offset: Offset(0, 2), // Shadow position
          blurRadius: 4, // Shadow blur
        ),
      ],
    );
  }

  static BoxDecoration roundeContainer(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_01),
          Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_01)
        ],
      ),
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
      boxShadow: [
        BoxShadow(
          color: Constant.grey.withOpacity(Constant.SIZE_005),
          spreadRadius: Constant.SIZE_02,
          blurRadius: Constant.SIZE_05,
          offset: Offset(Constant.SIZE_01, Constant.SIZE_04),
        ),
      ],
    );
  }

  static OutlineInputBorder textFieldOutlineDec() {
    return OutlineInputBorder(
      borderSide: BorderSide(color: Colors.black, width: Constant.SIZE_01),
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
    );
  }

  static OutlineInputBorder focusOnlineBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
      borderSide: BorderSide(
        color: Colors.black.withOpacity(0.5),
        width: Constant.SIZE_01,
        strokeAlign: Constant.SIZE_01,
      ),
      gapPadding: Constant.CONTAINER_SIZE_10,
    );
  }

  static ButtonStyle alertBoxButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Constant.GREEN_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_05),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_24,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

    static ButtonStyle alertDeleteBoxButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Constant.red,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_05),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_24,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

  static ButtonStyle errorOutlineButtonStyle() {
    return OutlinedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_05),
      ),
      side: BorderSide(
        color: Constant.red,
        //  width: 2.0,
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_24,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }

  static ButtonStyle outlineButtonStyle() {
    return OutlinedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.SIZE_05),
      ),
      side: BorderSide(
        color: Constant.GREEN_PRIMARY,
        //  width: 2.0,
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_24,
          vertical: Constant.CONTAINER_SIZE_12),
    );
  }
}
// 592