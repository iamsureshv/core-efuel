import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart'; // Import for SVG
import 'package:flutter/widgets.dart'; // For Image.network, Image.asset, etc.

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final dynamic title; // Allow dynamic type (String or Widget or Image)
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final TextStyle? titleTextStyle;
  final Color? backgroundColor;
  final bool isCenter;
  final Color? statusBarcolor;
  final Brightness? statusBarIconcolor;

  CustomAppBar({
    required this.title,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.titleTextStyle,
    this.backgroundColor,
    this.isCenter = false,
    this.statusBarcolor,
    this.statusBarIconcolor,
  });

  @override
  _CustomAppBarState createState() => _CustomAppBarState();

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight); // Default toolbar height
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: widget.statusBarcolor ?? Constant.WHITE_SECONDARY,
        statusBarIconBrightness: widget.statusBarIconcolor ?? Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      surfaceTintColor: Colors.transparent,
      backgroundColor: widget.backgroundColor ?? Constant.WHITE_PRIMARY,
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: widget.leading,
      ),
      actions: widget.actions,
      title: widget.isCenter == false
          ? _buildTitle(widget.title)
          : Center(child: _buildTitle(widget.title)),
    );
  }

  // Helper method to build the title widget based on its type
  Widget _buildTitle(dynamic title) {
    if (title is String) {
      return Text(
        title,
        style: widget.titleTextStyle ??
            AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
      );
    } else if (title is Widget) {
      return title; // If it's already a widget (e.g., an image widget)
    } else if (title is String) {
      // Handling SVG Image with Border Radius
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(8), // Border radius for rounded corners
        child: SizedBox(
          width: 32, // Reduced width
          height: 32, // Reduced height
          child: SvgPicture.asset(
            title, // Assuming the title is the SVG asset path
            fit:
                BoxFit.contain, // Ensures the image fits in the available space
          ),
        ),
      );
    } else if (title is String) {
      // Handling Asset Image with Border Radius
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(8), // Border radius for rounded corners
        child: SizedBox(
          width: 32, // Reduced width
          height: 32, // Reduced height
          child: Image.asset(
            title, // Assuming the title is the image asset path
            fit:
                BoxFit.contain, // Ensures the image fits in the available space
          ),
        ),
      );
    } else if (title is String) {
      // Handling Network Image with Border Radius
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(8), // Border radius for rounded corners
        child: SizedBox(
          width: 32, // Reduced width
          height: 32, // Reduced height
          child: Image.network(
            title, // Assuming the title is the image URL
            fit:
                BoxFit.contain, // Ensures the image fits in the available space
          ),
        ),
      );
    } else {
      return Container(); // Return an empty container if title is neither String nor Widget
    }
  }
}
