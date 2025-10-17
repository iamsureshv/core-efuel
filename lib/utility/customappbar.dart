import 'package:efuelsoft/common/app_imports.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final dynamic title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final TextStyle? titleTextStyle;
  final Color? backgroundColor;
  final bool isCenter;
  final Color? statusBarcolor;
  final Brightness? statusBarIconcolor;

  const CustomAppBar({
    super.key,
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
  CustomAppBarState createState() => CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: widget.isCenter,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: widget.statusBarcolor ?? Constant.WHITE_SECONDARY,
        statusBarIconBrightness: widget.statusBarIconcolor ?? Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      surfaceTintColor: Constant.transparent,
      backgroundColor: widget.backgroundColor ?? Constant.WHITE_PRIMARY,
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
      leading: Padding(
        padding: EdgeInsets.only(left: Constant.SIZE_08),
        child: widget.leading,
      ),
      actions: widget.actions,
      title: widget.isCenter == false
          ? _buildTitle(widget.title)
          : Center(child: _buildTitle(widget.title)),
    );
  }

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
      return title;
    } else if (title is String) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
        child: SizedBox(
          width: Constant.CONTAINER_SIZE_32,
          height: Constant.CONTAINER_SIZE_32,
          child: SvgPicture.asset(
            title,
            fit: BoxFit.contain,
          ),
        ),
      );
    } else if (title is String) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
        child: SizedBox(
          width: Constant.CONTAINER_SIZE_32,
          height: Constant.CONTAINER_SIZE_32,
          child: Image.asset(
            title,
            fit: BoxFit.contain,
          ),
        ),
      );
    } else if (title is String) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
        child: SizedBox(
          width: Constant.CONTAINER_SIZE_32,
          height: Constant.CONTAINER_SIZE_32,
          child: Image.network(
            title,
            fit: BoxFit.contain,
          ),
        ),
      );
    } else {
      return Container();
    }
  }
}
