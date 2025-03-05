import 'package:flutter/material.dart';
// import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/constant.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  CustomAppBar({
    required this.title,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      title: title,
      centerTitle: true, 
      actions: actions,
      flexibleSpace: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Constant.CONTAINER_SIZE_20),
          bottomRight: Radius.circular(Constant.CONTAINER_SIZE_20),
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Constant.WHITE_PRIMARY
            // gradient: LinearGradient(
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            //   colors: [
            //     Color.fromRGBO(113, 177, 245, 1),
            //     Color.fromRGBO(35, 84, 136, 1),
            //   ],
            // ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(50); 
}
